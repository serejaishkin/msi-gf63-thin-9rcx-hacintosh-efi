# UHD 630 ACPI extraction — Tahoe research

Status: **ASL source corrected; AML compilation and target-machine validation pending.**

## Target

- Intel UHD 630 at PCI 00:02.0.
- OpenCore PCI path: `PciRoot(0x0)/Pci(0x2,0x0)`.
- Firmware ACPI namespace path identified from the supplied machine dump:
  `\\_SB.PCI0.GFX0`.

## Current artifacts

- `SSDT-UHD630.dsl` — corrected to extend the existing firmware device with
  `External` + `Scope`; it no longer declares a new root-level `Device (GFX0)`.
- `SSDT-UHD630.aml` — old prototype only. **Do not enable it.** Its disassembly
  shows the incorrect root-level device scope.
- `ACPI_AUDIT.md` — records corrections, evidence limits, and remaining validation.

## What was corrected

- Correct ACPI namespace target: `\\_SB.PCI0.GFX0`.
- `framebuffer-con2-flags` is represented as a four-byte Buffer
  `20 00 00 00`, not a Unicode string.
- Existing DeviceProperties values are preserved in the ASL source.
- The function-0 `_DSM` query response is included.

## What is not yet proven

This runtime does not have ACPICA `iasl`; therefore the corrected source has not
been compiled or independently disassembled. The supplied DSDT and SSDTs still
need a fresh complete namespace check for duplicate `_DSM` methods and related
conflicts. No claim of a bootable or tested AML is made.

## Safety invariants

- OpenCore entry for `SSDT-UHD630.aml` remains disabled.
- Existing IGPU DeviceProperties remain in `config.plist`.
- `-wegnoegpu` and SIP configuration are unchanged.
- This SSDT cannot make the NVIDIA-wired HDMI port work through UHD 630.

Do not use this research branch as the only boot EFI.
