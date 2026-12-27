# ACPI audit — MSI GF63 Thin 9RCX (Tahoe)

## Source
- ACPI dump: `ACPI/` (DSDT + SSDTs, BIOS E16R3IMS.309, 26.03.2020).
- iGPU path (confirmed): `\_SB.PCI0.GFX0`.
- dGPU path (confirmed): `\_SB.PCI0.PEG0.PEGP`.

## Findings
- DSDT contains `GFX0` (32 occurrences) and `_DSM` (84 occurrences) — an IGPU `_DSM` likely exists in OEM DSDT. A duplicate `_DSM` in a custom SSDT would cause namespace collision. Do NOT add `_DSM` without decompiling first.
- `SSDT-NoHybGfx.aml` targets PEGP (dGPU disable), not IGPU — keep as is.
- Current IGPU properties are injected via OpenCore DeviceProperties (config.plist), which is the safe, working approach.
- iasl (ACPICA) is not available in this environment, so no AML was compiled/validated. No SSDT-UHD630.aml is shipped.

## Recommendation
- Keep IGPU properties in DeviceProperties for now.
- If moving to SSDT-UHD630.aml: decompile DSDT with iasl on Windows, verify existing GFX0 `_DSM`/`_INI`/`_STA`, build SSDT with only safe properties, compile, decompile back, check collisions, test disabled first.
- Do not remove duplicated keys from DeviceProperties until boot test confirms IGPU acceleration, brightness, sleep/wake, internal panel.

## Risk
- Unverified `_DSM` duplication → ACPI namespace conflict → boot failure.
- HDMI is wired to NVIDIA dGPU on this model; IGPU SSDT cannot fix HDMI.
