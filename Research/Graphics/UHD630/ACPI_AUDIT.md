# ACPI audit — SSDT-UHD630 (MSI GF63 Thin 9RCX)

## Final decision

**The firmware already defines an OEM `_DSM` directly on `\_SB.PCI0.GFX0` in OEM SSDT1. Do not add a second `_DSM`. Keep all 18 graphics properties in OpenCore DeviceProperties.**

The full ACPI set was disassembled by the local ACPICA iASL 20250807 tool, as recorded in `ACPI-Audit/REPORT.md`, `DECOMPILE.md`, and `COMPILATION_LOG.txt`. The OEM method handles power/display notifications under UUID `3e5b41c6-eb1d-4260-9d15-c71fbadae414`; OEM SSDT6 also references the four-argument method.

A previous raw-byte scan in this audit missed the OEM method because it did not correctly reconstruct all nested AML scopes. The complete iASL disassembly is the authoritative evidence and supersedes that preliminary scan.

## Corrected structural placeholder

`ACPI-Audit/SSDT-UHD630-FIXED.dsl` is the reconstructed source for the 74-byte `SSDT-UHD630-FIXED.aml` artifact. The saved local compile log was produced from an earlier 2674-byte source copy that was not committed. The current 536-byte source still needs its own CI compile/round-trip. It only declares:

- `External (_SB_.PCI0.GFX0, DeviceObj)`
- `Scope (\_SB.PCI0.GFX0)`

The scope is empty. The table has no functional payload, adds no properties, does not redefine `_ADR`, and does not add a second `_DSM`. Keep it out of the production EFI; it is retained as a verified structural example only.

## Old prototype

The root-level `SSDT-UHD630.aml` and `SSDT-UHD630.dsl` are the original 662-byte prototype and its disassembly. They contain a root-level `Device (GFX0)` and a duplicate `_DSM`; do not use them.

## Property injection

All 18 existing IGPU properties remain in:

`EFI/OC/config.plist → DeviceProperties → PciRoot(0x0)/Pci(0x2,0x0)`

In particular, `framebuffer-con2-flags` is the four-byte value `20 00 00 00`. No framebuffer properties were moved to ACPI.

## OpenCore safety state

- The `SSDT-UHD630.aml` Add entry remains `Enabled = false`.
- The placeholder AML is not copied into `EFI/OC/ACPI`.
- `-wegnoegpu` is unchanged.
- `csr-active-config = AAAAAA==`; SIP remains fully enabled.
- No existing ACPI table or kext was changed by this audit.

The disabled config entry references a file that is not present at `EFI/OC/ACPI/SSDT-UHD630.aml`. It is only a placeholder and remains disabled.

## HDMI limitation

The physical HDMI path is reported to be wired through the NVIDIA GTX 1050 Ti. UHD 630 property injection cannot reroute the port or supply a macOS driver for that GPU. Do not change `-wegnoegpu` as part of this ACPI work.

## Remaining work

- CI validation should repeat the OEM table disassembly and compile/round-trip the empty placeholder source.
- No production SSDT should be enabled unless a concrete, non-conflicting function is identified.
- Real macOS tests remain necessary for UHD 630 acceleration, brightness, sleep/wake, and any separate HDMI investigation.

See `ACPI-Audit/REPORT.md` for the detailed report and hashes.
