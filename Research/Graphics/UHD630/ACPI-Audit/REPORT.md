# ACPI-аудит и исправление SSDT-UHD630 — MSI GF63 Thin 9RCX

## 1. Обзор

Произведён полный аудит ACPI-пространства имён ноутбука MSI GF63 Thin 9RCX
(BIOS E16R3IMS.309, i7-9750H, Intel UHD 630, NVIDIA GTX 1050 Ti) для подготовки
SSDT-UHD630.aml. Выявлены критические проблемы в ранее собранной таблице,
которые делали её unsafe для использования.

## 2. Инструменты

- **ACPICA iASL версии 20250807** (последний релиз с Windows-бинарником iasl.exe;
  с релиза 20260930 Windows-пакеты прекращены)
- Источник: https://github.com/open-acpica/acpica/releases/tag/20250807
- Файл: `iasl-win-20250807.zip` → `iasl.exe`

## 3. Исследование OEM-таблиц

Все таблицы из `ACPI/` десассемблированы:
- `dsdt.dsl` — DSDT (MSI_NB MEGABOOK, INTL, 20160527)
- `ssdt.dsl` — CpuSsdt
- `ssdt1.dsl` — SaSsdt (System Agent — содержит GFX0._DSM!)
- `ssdt2.dsl` — PegSsdt
- `ssdt3.dsl` — xh_cfhd4
- `ssdt4.dsl` — ADebTabl
- `ssdt5.dsl` — SgPeg
- `ssdt6.dsl` — OptTabl (ссылается на GFX0._DSM)

### Подтверждённый ACPI namespace

```
\_SB.PCI0.GFX0        — Intel UHD 630, PCI 00:02.0 (_ADR = 0x00020000)
\_SB.PCI0.PEG0.PEGP   — NVIDIA GTX 1050 Ti
```

### Наличие OEM _DSM на GFX0

**Да, OEM `_DSM` уже существует на GFX0.** Найдено в `ACPI/ssdt1.dsl`:

```
Scope (\_SB.PCI0.GFX0)
{
    ...
    Method (_DSM, 4, Serialized)  // строка 2592
    {
        If ((Arg0 == ToUUID ("3e5b41c6-eb1d-4260-9d15-c71fbadae414")))
        {
            Switch (ToInteger (Arg2))
            {
                Case (Zero):    Return (0x0001E7FF)  // iGfx Supported Functions Bitmap
                Case (One):     ...                   // Adapter Power State Notification
                Case (0x02):    ...                   // Display Power State Notification
                Case (0x03):    ...                   // BIOS POST Completion Notification
                Case (0x04 - 0x10): ...               // различные уведомления
            }
        }
        Return (Buffer (One) { 0x00 })
    }
}
```

Также `ssdt6.dsl` явно объявляет:
```
External (_SB_.PCI0.GFX0._DSM, MethodObj)  // 4 Arguments
```
и вызывает:
```
\_SB.PCI0.GFX0._DSM (MUID, REVI, SFNC, XRG0)
```

### Вывод по _DSM

- OEM `_DSM` на GFX0 существует и обрабатывает UUID `3e5b41c6-eb1d-4260-9d15-c71fbadae414`
- Он не возвращает пакет свойств framebuffer для macOS — только состояния питания и уведомления
- **Добавлять второй `_DSM` на GFX0 нельзя** — это вызовет конфликт пространства имён ACPI
- Безопасного объединения свойств в существующий `_DSM` без риска поломки OEM-логики питания/дисплея не существует
- **Решение: все свойства инжекции фреймбуфера оставлены в `config.plist` → `DeviceProperties`**

## 4. Проблемы в старой SSDT-UHD630.aml

| Проблема | Описание | Риск |
|----------|----------|------|
| `Device (GFX0)` вместо `Scope (\_SB.PCI0.GFX0)` | Создаёт дубликат существующего устройства GFX0 в пространстве имён | Конфликт ACPI, возможен kernel panic при загрузке |
| `_DSM` метод в таблице | GFX0 уже имеет OEM _DSM (ssdt1.dsl) | Дубликат метода — конфликт пространства имён |
| `framebuffer-con2-flags` в десассемблере отображался как `Unicode (" ")` | Неверное толкование буфера `20 00 00 00` десассемблером iasl (0x20 = пробел) | Данные в AML были верны, но источник вводил в заблуждение |
| `_ADR` переопределен | Уже есть в DSDT | Избыточно, потенциальный конфликт |

## 5. Исправленная таблица SSDT-UHD630-FIXED

### Структура

```asl
DefinitionBlock ("SSDT-UHD630-FIXED.aml", "SSDT", 2, "MSI_NB", "UHD630", 0x00000000)
{
    External (_SB_.PCI0.GFX0, DeviceObj)

    Scope (\_SB.PCI0.GFX0)
    {
        // Пустое расширение существующего устройства GFX0.
        // _DSM не добавляется из-за существующего OEM _DSM.
    }
}
```

### Основные исправления

1. `Device (GFX0)` → `Scope (\_SB.PCI0.GFX0)` — нет дубликата устройства
2. Убран `_ADR` — уже есть в DSDT
3. Убран `_DSM` — уже есть в OEM SSDT (ssdt1.dsl)
4. Добавлено `External (_SB_.PCI0.GFX0, DeviceObj)` — корректная ссылка на существующее устройство

### Статус

Таблица скомпилирована успешно (0 ошибок, 0 предупреждений), но **оставлена в отключённом состоянии** (`Enabled = false`), так как не несёт функциональной нагрузки без безопасного способа добавления свойств. Все свойства остаются в `DeviceProperties` config.plist.

## 6. Сопоставление свойств с config.plist

| Свойство | Значение в config.plist | Тип / байты | Через ACPI _DSM? | Безопасно перенести? | Решение |
|----------|------------------------|-------------|-------------------|---------------------|---------|
| AAPL,slot-name | "Internal@0,2,0" | Строка | Нет (требует Apple UUID) | Нет | Оставить в DeviceProperties |
| device_type | "VGA compatible controller" | Строка | Нет | Нет | Оставить в DeviceProperties |
| disable-agdc | 01 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| enable-backlight-registers-alternative-fix | 01 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| enable-backlight-smoother | 01 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con1-busid | 02 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con1-enable | 01 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con1-index | 02 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con1-type | 00 08 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con2-busid | 00 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con2-enable | 01 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con2-flags | 20 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con2-index | FF FF FF FF | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con2-pipe | 00 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-con2-type | 01 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-patch-enable | 01 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| framebuffer-portcount | 02 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |
| rps-control | 01 00 00 00 | Buffer 4 | Нет | Нет | Оставить в DeviceProperties |

**Ни одно свойство не перенесено в SSDT** — отсутствие безопасного способа добавления _DSM на GFX0 (уже занят OEM).

## 7. HDMI и framebuffer

- HDMI физически подключён через NVIDIA GTX 1050 Ti (`\_SB.PCI0.PEG0.PEGP`)
- Внутренний экран работает через Intel UHD 630 (`\_SB.PCI0.GFX0`)
- SSDT-UHD630 не может обеспечить работу HDMI через Intel UHD 630
- Параметр `-wegnoegpu` в boot-args оставлен без изменений — отключает dGPU на уровне WhateverGreen
- Не вносились изменения в существующие framebuffer-патчи

## 8. Результаты компиляции

```
Intel ACPI Component Architecture
ASL+ Optimizing Compiler/Disassembler version 20250807

ASL Input:     SSDT-UHD630-FIXED.dsl - 2674 bytes
AML Output:    SSDT-UHD630-FIXED.aml - 74 bytes

Compilation successful. 0 Errors, 0 Warnings, 0 Remarks, 0 Optimizations
```

Обратная декомпиляция подтверждена:
- `External (_SB_.PCI0.GFX0, DeviceObj)` — ссылка на существующее устройство
- `Scope (\_SB.PCI0.GFX0)` — расширение без дублирования
- Пустое тело — нет конфликтующих методов

## 9. Остающиеся конфликты

- **Невозможно безопасно добавить _DSM на GFX0** — OEM _DSM уже существует (ssdt1.dsl)
- **Все framebuffer-свойства остаются в DeviceProperties** config.plist
- **SSDT-UHD630-FIXED.aml оставлен выключенным** — не загружается OpenCore

## 10. Проверки, требующие реальной загрузки macOS

- Корректное обнаружение Intel UHD 630 без SSDT-UHD630
- Аппаратное ускорение графики (QE/CI)
- Подсветка внутреннего дисплея
- Сон и пробуждение (sleep/wake)
- Работа других ACPI-таблиц вместе с загруженным SSDT-UHD630-FIXED (если будет включён)

## 11. Изменённые файлы

| Файл | Действие |
|------|----------|
| `Research/Graphics/UHD630/ACPI-Audit/SSDT-UHD630-FIXED.dsl` | Создан (исправленный исходник) |
| `Research/Graphics/UHD630/ACPI-Audit/SSDT-UHD630-FIXED.aml` | Создан (скомпилировано, 74 байта) |
| `Research/Graphics/UHD630/ACPI-Audit/REPORT.md` | Создан (этот отчёт) |
| `Research/Graphics/UHD630/ACPI-Audit/DECOMPILE.md` | Создан (результаты декомпиляции) |
| `Research/Graphics/UHD630/ACPI-Audit/COMPILATION_LOG.txt` | Создан (журнал компиляции) |
| `Research/Graphics/UHD630/ACPI-Audit/SHA256SUMS.txt` | Создан (контрольные суммы) |
| `Research/Graphics/UHD630/ACPI-Audit/TOOLS.md` | Создан (версии инструментов) |
| `Research/Graphics/UHD630/ACPI_AUDIT.md` | Обновлён (отражает реальное состояние) |
| `EFI/OC/ACPI/SSDT-UHD630.aml` | Оставлен, `Enabled = false` (не изменялся функционально) |
| `EFI/OC/config.plist` | Не изменён (свойства оставлены в DeviceProperties) |

## 12. Commit

Ветка: `tahoe` (main не изменён)
