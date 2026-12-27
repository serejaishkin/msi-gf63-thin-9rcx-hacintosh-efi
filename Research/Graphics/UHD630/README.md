# UHD 630 ACPI extraction — Tahoe research

Status: **ASL source corrected; firmware AML preliminarily inspected; ACPICA compile/round-trip and laptop validation pending.**

## Target

- Intel UHD 630 at PCI 00:02.0.
- OpenCore PCI path: `PciRoot(0x0)/Pci(0x2,0x0)`.
- Firmware ACPI namespace path: `\\_SB.PCI0.GFX0`.
- Firmware dump: MSI GF63 Thin 9RCX, BIOS E16R3IMS.309 (2020-03-26).

## Current artifacts

- `SSDT-UHD630.dsl` — corrected to extend the existing firmware device with `External` + `Scope`; it no longer declares a new root-level `Device (GFX0)`.
- `SSDT-UHD630.aml` — old prototype only. **Do not enable it.** Its namespace scope is wrong.
- `ACPI_AUDIT.md` — table hashes, preliminary namespace findings, corrections, and validation blockers.
- `.github/workflows/validate-uhd630-ssdt.yml` — CI workflow to compile and round-trip disassemble the corrected source.

## Firmware namespace finding

Preliminary raw-AML inspection found no direct firmware definition of `\\_SB.PCI0.GFX0._DSM`. The DSDT has a `_DSM` under child `B0D4`; SSDT1 has one under `GFX0.PARM`; SSDT6 declares an external four-argument `GFX0._DSM` reference. This suggests the new method is not a duplicate and may satisfy that existing reference. Full ACPICA disassembly is still required before approval.

## What was corrected

- Correct ACPI namespace target: `\\_SB.PCI0.GFX0`.
- `framebuffer-con2-flags` is a four-byte Buffer `20 00 00 00`, not a Unicode string.
- All 18 existing IGPU DeviceProperties pairs are represented in the ASL source.
- The function-0 `_DSM` query response is included.

## What is not yet proven

No successful ACPICA compilation or round-trip artifact has been retrieved yet. No bootable or tested AML is claimed. The CI workflow must pass, the complete firmware table set must be checked with `iasl -da`, and the target laptop must be tested.

## Safety invariants

- OpenCore entry for `SSDT-UHD630.aml` remains disabled.
- Existing IGPU DeviceProperties remain in `config.plist`.
- `-wegnoegpu` and SIP configuration are unchanged.
- This SSDT cannot make the NVIDIA-wired HDMI port work through UHD 630.

Do not use this research branch as the only boot EFI.
