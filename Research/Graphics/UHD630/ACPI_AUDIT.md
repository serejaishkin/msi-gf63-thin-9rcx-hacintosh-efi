# ACPI-аудит — MSI GF63 Thin 9RCX (подготовка SSDT-UHD630)

## Инструмент
- **ACPICA iASL ( 디зассемблер/компилятор), версия 20250807**
- Источник: https://github.com/open-acpica/acpica/releases/tag/20250807 (архив `iasl-win-20250807.zip`)
- Windows-бинарники ACPICA прекращены с релиза 20260930, поэтому 20250807 — последний релиз с `iasl.exe`.

## Дамп
- Папка `ACPI/` — BIOS E16R3IMS.309, дата 26.03.2020
- Таблицы десассемблированы: `dsdt.dsl`, `ssdt.dsl`…`ssdt6.dsl`
- DSDT: `MSI_NB MEGABOOK`, OEM ID `INTL`, дата 20160527

## Пространство имён ACPI (из dsdt.dsl)

### Устройство iGPU (Intel UHD 630)
```
Device (GFX0)        // _SB.PCI0.GFX0, PCI 00:02.0
{
    Name (_ADR, 0x00020000)  // адрес 00:02.0
}
```
- **У GFX0 НЕТ** методов `_DSM`, `_INI`, `_STA` — только `_ADR`.
- `Scope (_SB.PCI0.GFX0)` содержит только метод `_DEP` (зависимости).
- Дочерние устройства: `B0D4` (свой `_DSM`, не конфликтует с GFX0), `IPU0`.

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

## Вывод

**Безопасно добавить SSDT-UHD630.aml**, который расширяет `GFX0` инжектом свойств (аналогично `DeviceProperties` в `config.plist`), потому что:
1. У `GFX0` нет собственного `_DSM` — конфликта пространства имён не будет.
2. Нет `_INI` / `_STA`, которые могли бы переопределить добавленные свойства.

## Свойства, которые можно перенести из config.plist в SSDT-UHD630

Текущие `DeviceProperties` для `PciRoot(0x0)/Pci(0x2,0x0)`:
- `AAPL,slot-name` = "Internal@0,2,0"
- `device_type` = "VGA compatible controller"
- `disable-agdc`
- `enable-backlight-registers-alternative-fix`
- `enable-backlight-smoother`
- `framebuffer-con1-*` (HDMI/DP коннектор 1)
- `framebuffer-con2-*` (коннектор 2)
- `framebuffer-patch-enable`
- `framebuffer-portcount`
- `rps-control`

## План реализации SSDT-UHD630.dsl
1. Создать `SSDT-UHD630.dsl` с `Device (GFX0)` и `_DSM` методом, возвращающим пакет свойств (в формате, совместимом с WhateverGreen).
2. Скомпилировать `iasl.exe SSDT-UHD630.dsl`.
3. Десассемблировать обратно и проверить отсутствие коллизий с `dsdt.dsl`.
4. Добавить в `EFI/OC/ACPI/SSDT-UHD630.aml` в **отключённом** состоянии.
5. Протестировать загрузку, ускорение, подсветку, сон/пробуждение.
6. Только после успеха убрать дублирующие ключи из `DeviceProperties` в `config.plist`.

## Важное ограничение
HDMI на этой модели работает через NVIDIA dGPU (`PEGP`), а не через iGPU. SSDT-UHD630 не может заставить HDMI работать через Intel UHD 630.

## Статус
Аудит завершён. AML-файл ещё не создан — требуется написание `.dsl`, компиляция и тестовая загрузка.
