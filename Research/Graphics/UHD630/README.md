# UHD 630 ACPI — Tahoe research

Status: **OEM GFX0._DSM found. Do not add a second _DSM. Keep framebuffer properties in OpenCore DeviceProperties.**

## Hardware / namespace

- MSI GF63 Thin 9RCX, BIOS E16R3IMS.309.
- Intel UHD 630 at PCI 00:02.0.
- ACPI path: `\_SB.PCI0.GFX0`.

## Confirmed firmware finding

ACPICA iASL 20250807 full disassembly of the supplied ACPI tables found an existing OEM
`_DSM` directly under `\_SB.PCI0.GFX0` in OEM SSDT1. It handles OEM power/display
notification functions using UUID `3e5b41c6-eb1d-4260-9d15-c71fbadae414`.
OEM SSDT6 also declares and calls this four-argument method.

A second `GFX0._DSM` would conflict with the firmware method. Do not add or replace it.
No safe method merge has been established.

## Artifacts

- `SSDT-UHD630.aml` and `SSDT-UHD630.dsl` in this folder are the old, unsafe prototype
  and its disassembly. Do not use them.
- `ACPI-Audit/SSDT-UHD630-FIXED.aml` is the locally compiled 74-byte empty `External` + `Scope` placeholder and has no functional payload. The committed `.dsl` is a reconstructed source copy; CI must recompile and round-trip this exact file. Keep the AML out of the production EFI.
- `ACPI-Audit/REPORT.md` contains the findings and compile evidence.

## Production decision

Keep all 18 UHD 630 properties in `EFI/OC/config.plist` under
`DeviceProperties → PciRoot(0x0)/Pci(0x2,0x0)`. Do not enable the placeholder SSDT.
The existing config entry remains disabled; no AML is present at
`EFI/OC/ACPI/SSDT-UHD630.aml`.

SIP and `-wegnoegpu` remain unchanged. The HDMI connector issue is separate from UHD 630
property injection and cannot be fixed by this empty SSDT.

Do not use this research branch as the only boot EFI.
