# ACPI-аудит и исправление SSDT-UHD630 — MSI GF63 Thin 9RCX

## Итог

**Локальный аудит iASL 20250807 выявил OEM `_DSM` непосредственно на `\_SB.PCI0.GFX0` в firmware SSDT1. Второй `_DSM` добавлять нельзя.** Попытка перенести свойства в новый метод конфликтует с существующей OEM-логикой уведомлений питания и дисплея.

Поэтому корректное решение — оставить все 18 свойств UHD 630 в `DeviceProperties` OpenCore. Скомпилированный `SSDT-UHD630-FIXED.aml` содержит только пустое расширение существующего namespace. Он не добавляет функциональности и не должен включаться в production EFI.

## Аппаратная и firmware-конфигурация

- Ноутбук: MICRO-STAR GF63 THIN 9RCX
- BIOS: E16R3IMS.309, 2020-03-26
- CPU: Intel Core i7-9750H
- iGPU: Intel UHD Graphics 630, PCI 00:02.0
- dGPU: NVIDIA GTX 1050 Ti, ACPI path `\_SB.PCI0.PEG0.PEGP`
- iGPU ACPI path: `\_SB.PCI0.GFX0`

Исследован полный комплект ACPI-таблиц из `ACPI.zip`: DSDT и шесть SSDT.

## Ключевой результат: OEM _DSM уже существует

Полная декомпиляция ACPICA iASL 20250807 обнаружила в `ssdt1.dsl`:

```asl
Scope (\_SB.PCI0.GFX0)
{
    Method (_DSM, 4, Serialized)
    {
        If ((Arg0 == ToUUID ("3e5b41c6-eb1d-4260-9d15-c71fbadae414")))
        {
            Switch (ToInteger (Arg2))
            {
                Case (Zero): Return (0x0001E7FF)
                // OEM adapter/display power and BIOS notification functions
            }
        }
        Return (Buffer (One) { 0x00 })
    }
}
```

Метод обслуживает OEM UUID `3e5b41c6-eb1d-4260-9d15-c71fbadae414` и bitmap поддерживаемых функций `0x0001E7FF`. Это не пустой заглушечный метод: он используется для OEM уведомлений управления питанием/дисплеем.

`ssdt6.dsl` также объявляет внешний четырёхаргументный метод `\_SB.PCI0.GFX0._DSM` и вызывает его со стороны PEGP. Следовательно, сохранение OEM метода принципиально важно.

**Вывод:** второй `_DSM` на `GFX0` создавать нельзя. Безопасное объединение Apple property-injection поведения с OEM методом не доказано. Подменять OEM реализацию нельзя.

## Почему старый SSDT-UHD630 был неправильным

Старый `Research/Graphics/UHD630/SSDT-UHD630.aml` (662 байта) содержал:

- новый корневой `Device (GFX0)` вместо Scope существующего `\_SB.PCI0.GFX0`;
- второй `_DSM`, который конфликтовал бы с OEM методом;
- лишнее переопределение `_ADR`;
- iASL-представление `framebuffer-con2-flags` как `Unicode (" ")`. По локальному raw-AML аудиту байты `20 00 00 00` в бинарнике были корректными; это неоднозначность декомпиляции ASCII-пробела, а не доказанная порча AML.

Этот старый AML не использовать.

## Что сделано

Создана минимальная структурно корректная таблица:

```asl
DefinitionBlock ("", "SSDT", 2, "MSI_NB", "UHD630", 0x00000000)
{
    External (_SB_.PCI0.GFX0, DeviceObj)

    Scope (\_SB.PCI0.GFX0)
    {
    }
}
```

Она:
- расширяет уже существующее устройство через `External` + `Scope`;
- не создаёт дубликат `Device (GFX0)`;
- не добавляет второй `_DSM`;
- не переопределяет `_ADR`;
- не переносит ни одного свойства.

## Результат компиляции и round-trip

Локальный исполнитель сохранил результат ACPICA iASL 20250807: 0 ошибок, 0 предупреждений, AML 74 байта и успешную обратную декомпиляцию. Однако журнал относится к исходному DSL объёмом 2674 байта, который не был добавлен в репозиторий.

В репозитории восстановлен семантически эквивалентный `SSDT-UHD630-FIXED.dsl` объёмом 536 байт. Его повторная компиляция ещё не подтверждена. Сохранённый 74-байтовый AML проверен по SHA-256 `5810bc1c8c669eca32c17712f50c2393de1fc3af9c95769e1cd290f78f686416`; текущий DSL должен пройти отдельный CI compile/round-trip перед тем, как считать исходник полностью верифицированным.

## Все 18 свойств остаются в DeviceProperties

Ниже — политика для всех текущих свойств IGPU:

- `AAPL,slot-name`
- `device_type`
- `disable-agdc`
- `enable-backlight-registers-alternative-fix`
- `enable-backlight-smoother`
- `framebuffer-con1-busid`
- `framebuffer-con1-enable`
- `framebuffer-con1-index`
- `framebuffer-con1-type`
- `framebuffer-con2-busid`
- `framebuffer-con2-enable`
- `framebuffer-con2-flags`
- `framebuffer-con2-index`
- `framebuffer-con2-pipe`
- `framebuffer-con2-type`
- `framebuffer-patch-enable`
- `framebuffer-portcount`
- `rps-control`

Все остаются в `EFI/OC/config.plist → DeviceProperties → PciRoot(0x0)/Pci(0x2,0x0)`. Значение `framebuffer-con2-flags` в config — Base64 `IAAAAA==`, то есть байты `20 00 00 00`.

## Безопасность EFI

Проверено в текущем `tahoe`:

- запись `SSDT-UHD630.aml` в ACPI Add остаётся `Enabled = false`;
- исходные IGPU DeviceProperties сохранены;
- `-wegnoegpu` не менялся;
- `csr-active-config = AAAAAA==`, SIP остаётся полностью включённым;
- новый пустой AML не размещён в `EFI/OC/ACPI` и не загружается.

В `config.plist` осталась отключённая запись-плейсхолдер для `SSDT-UHD630.aml`; файл по этому пути в `EFI/OC/ACPI` отсутствует. Это не менялось в рамках данного аудита.

## HDMI

Согласно аппаратному наблюдению, физический HDMI связан с NVIDIA GTX 1050 Ti. UHD 630 SSDT не может перенаправить физический порт и не может добавить macOS драйвер для GTX 1050 Ti. `-wegnoegpu` не менять в рамках этой задачи.

## Проверки, которые всё ещё требуют ноутбука

Пустая таблица не нуждается в загрузочном тесте как функциональный патч, поскольку её не следует включать. Отдельно на реальном macOS остаётся проверить:
- UHD 630 detection и QE/CI;
- внутренний экран и яркость;
- sleep/wake;
- HDMI только в рамках отдельного исследования dGPU-маршрутизации.

## Файлы

- `ACPI-Audit/REPORT.md` — этот отчёт.
- `ACPI-Audit/DECOMPILE.md` — round-trip AML.
- `ACPI-Audit/COMPILATION_LOG.txt` — лог компиляции.
- `ACPI-Audit/SHA256SUMS.txt` — хеши.
- `ACPI-Audit/TOOLS.md` — сведения об iASL.
- `ACPI-Audit/SSDT-UHD630-FIXED.dsl` — исходник пустого namespace extension.
- `ACPI-Audit/SSDT-UHD630-FIXED.aml` — скомпилированный 74-байтовый AML.

Ветка: `tahoe`. `main` не изменялась.
