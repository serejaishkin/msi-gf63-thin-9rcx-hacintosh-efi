# ACPI-аудит — MSI GF63 Thin 9RCX (UHD 630, SSDT-UHD630)

## Статус: ЗАВЕРШЁН

Все проверки проведены. SSDT-UHD630.FIXED.aml скомпилирован и верифицирован, но оставлен в отключённом состоянии из-за отсутствия безопасного способа добавления свойств через _DSM.

## Инструмент

- **ACPICA iASL версия 20250807**
- Путь: `C:\Users\Сергей\Downloads\iasl-win-20250807\iasl.exe`
- Источник: https://github.com/open-acpica/acpica/releases/tag/20250807

## Дамп

- `ACPI/` — BIOS E16R3IMS.309, дата 26.03.2020
- Таблицы десассемблированы: `dsdt.dsl`, `ssdt1.dsl`…`ssdt6.dsl`
- DSDT: `MSI_NB MEGABOOK`, OEM ID `INTL`, дата 20160527

## Пространство имён ACPI (из dsdt.dsl)

### Устройство iGPU (Intel UHD 630)
```
Device (GFX0)        // _SB.PCI0.GFX0, PCI 00:02.0 (_ADR = 0x00020000)
{
    Name (_ADR, 0x00020000)
}
Scope (_SB.PCI0.GFX0)
{
    Method (_DEP, 0, NotSerialized)  // только зависимости
}
```

### Устройство dGPU (NVIDIA GTX 1050 Ti)
```
Device (PEG0)        // _SB.PCI0.PEG0
{
    Device (PEGP)    // _SB.PCI0.PEG0.PEGP
    {
        Name (_ADR, Zero)
    }
}
```

## КРИТИЧЕСКОЕ ОТКРЫТИЕ: OEM _DSM на GFX0 уже существует

Найдено в `ACPI/ssdt1.dsl` (строка 2592):

```
Scope (\_SB.PCI0.GFX0)
{
    Method (_DSM, 4, Serialized)
    {
        If ((Arg0 == ToUUID ("3e5b41c6-eb1d-4260-9d15-c71fbadae414")))
        {
            Switch (ToInteger (Arg2))
            {
                Case (Zero):    Return (0x0001E7FF)  // iGfx Supported Functions Bitmap
                Case (One):     ...                   // Adapter Power State Notification
                Case (0x02-0x10): ...                 // разные уведомления дисплея/питания
            }
        }
        Return (Buffer (One) { 0x00 })
    }
}
```

Также `ssdt6.dsl` строка 27 явно ссылается:
```
External (_SB_.PCI0.GFX0._DSM, MethodObj)  // 4 Arguments
```

## Вывод

**Добавлять второй _DSM на GFX0 нельзя** — конфликт пространства имён ACPI.
**Все свойства инжекции фреймбуфера оставлены в `config.plist` → `DeviceProperties`.**

## Исправленная таблица

- Исходник: `Research/Graphics/UHD630/ACPI-Audit/SSDT-UHD630-FIXED.dsl`
- AML: `Research/Graphics/UHD630/ACPI-Audit/SSDT-UHD630-FIXED.aml` (74 байта)
- Компиляция: 0 ошибок, 0 предупреждений
- Структура: `Scope (\_SB.PCI0.GFX0)` + `External` (без дубликата Device, без _DSM)
- Статус в config.plist: `Enabled = false` (не загружается OpenCore)
- Функциональная нагрузка: нет (пустое тело Scope) — properties остаются в DeviceProperties

## Старые проблемы (исправлены)

| Проблема в старом SSDT-UHD630.aml | Решение |
|-----------------------------------|---------|
| `Device (GFX0)` — дубликат существующего устройства | `Scope (\_SB.PCI0.GFX0)` |
| Собственный `_DSM` — конфликт с OEM _DSM | Удалён |
| `_ADR` — уже есть в DSDT | Удалён |
| `framebuffer-con2-flags` — неверное толкование в десассемблере | Dokumentiert в REPORT.md |

## Файлы в Research/Graphics/UHD630/ACPI-Audit/

- `SSDT-UHD630-FIXED.dsl` — исправленный исходник
- `SSDT-UHD630-FIXED.aml` — скомпилированная таблица (disabled)
- `REPORT.md` — полный отчёт аудита
- `DECOMPILE.md` — результаты обратной декомпиляции
- `COMPILATION_LOG.txt` — журнал компиляции
- `SHA256SUMS.txt` — контрольные суммы
- `TOOLS.md` — версии инструментов

## Ветка

`tahoe` (main не изменён)
