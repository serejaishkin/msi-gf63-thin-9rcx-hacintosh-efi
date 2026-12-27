# ACPI audit — SSDT-UHD630 (MSI GF63 Thin 9RCX)

## Status

**ASL source corrected. Firmware namespace preliminarily inspected. AML compilation and target-machine validation are still pending.**

The corrected source is `SSDT-UHD630.dsl`. The old `SSDT-UHD630.aml` is a prototype and must not be enabled. Its embedded ASL indicates the wrong root-level `Device (GFX0)` construction rather than an extension of the firmware device at `\\_SB.PCI0.GFX0`.

## Exact firmware dump examined

The supplied `ACPI.zip` contains DSDT and six SSDTs, plus the other ACPI tables. Its Report.json identifies:

- Laptop: MICRO-STAR GF63 THIN 9RCX
- BIOS: E16R3IMS.309, 2020-03-26
- Intel UHD Graphics 630: PCI 00:02.0, ACPI path `\\_SB.PCI0.GFX0`

Archive SHA-256:
`a9aeda1d05df6ed57770a386e8a0fe68f892c05f7182009209777bd16c99109d`

Relevant table SHA-256 values:

- DSDT: `b7515a8faed042fd2d5dfdd98128975d8ca4251d5c95972ae056b4e200a26d89`
- SSDT1 (OEM ID SaSsdt, table ID SaSsdt): `3df31aa504784b7a24327d6a9c474e81ffe58b86701dac40ceaac49a24cf312a`
- SSDT6 (OEM ID OptRef, table ID OptTabl): `7771f9d4c9605e7ee8c85981d145bd7c08b22f362454796df5d05660fb3688f9`

## Preliminary raw-AML namespace findings

The following is a manual inspection of AML package/declaration bytes, not a substitute for ACPICA's full disassembler and namespace validation:

1. DSDT declares `Device (GFX0)` under `\\_SB.PCI0`, with `_ADR = 0x00020000`.
2. The nearby DSDT `_DSM` is inside child device `B0D4`, not directly on `GFX0`.
3. SSDT1 declares a `_DSM` under `\\_SB.PCI0.GFX0.PARM`, not directly on `GFX0`.
4. SSDT6 contains an `External` declaration for `\\_SB.PCI0.GFX0._DSM` as a four-argument method. The table also has a method on the PEGP side that uses this reference.
5. The raw declaration scan did not identify a firmware definition of `\\_SB.PCI0.GFX0._DSM` in the supplied DSDT/SSDT set. This is a strong indication that the new method is not duplicating an existing direct GFX0._DSM, but it still needs confirmation from a complete `iasl -da` disassembly.

This finding is important: the new GFX0._DSM may also satisfy an existing firmware SSDT external reference. Do not remove or rewrite the PEGP-side logic as part of this task.

## Corrections made to ASL source

1. Replaced the erroneous root-level `Device (GFX0)` declaration with:
   - `External (\\_SB.PCI0.GFX0, DeviceObj)`
   - `Scope (\\_SB.PCI0.GFX0)`
2. Replaced the incorrect `Unicode (" ")` value for `framebuffer-con2-flags` with a four-byte buffer `20 00 00 00`.
3. Preserved all 18 key/value pairs currently present in the IGPU DeviceProperties block, including:
   - `AAPL,slot-name`
   - `device_type`
   - backlight and AGDC properties
   - connector 1 and connector 2 properties
   - framebuffer patch/port count and RPS control
4. Added the conventional function-0 query response to `_DSM`; the property package is returned for other function requests.
5. Did not invent `AAPL,ig-platform-id`; it is not present in the inspected IGPU DeviceProperties dictionary.

The package contains 36 elements (18 key/value pairs).

## CI compilation path

A GitHub Actions workflow was added at `.github/workflows/validate-uhd630-ssdt.yml`. It is restricted to the `tahoe` branch, installs ACPICA tools on an Ubuntu runner, compiles the DSL, disassembles the produced AML, checks the namespace/method/property markers, and uploads the compiler output and checksums as an artifact.

The workflow has been committed, but no completed run or artifact has yet been returned. Therefore compilation is not yet claimed as successful.

## OpenCore safety state

- `SSDT-UHD630.aml` remains `Enabled = false` in `EFI/OC/config.plist`.
- All 18 original IGPU DeviceProperties remain intact.
- Boot argument `-wegnoegpu` remains unchanged.
- `csr-active-config` remains `AAAAAA==` (SIP fully enabled).
- No existing ACPI table or other kext/config entry was changed by this task.

## Required before any AML can be approved

1. Obtain a successful CI build using ACPICA `iasl`.
2. Review all compiler warnings and errors.
3. Review the round-trip disassembly and confirm the exact method path
   `\\_SB.PCI0.GFX0._DSM`, four arguments, package length, strings, and all buffer bytes.
4. Disassemble the supplied DSDT and all six SSDTs together with `iasl -da`; verify no duplicate direct `GFX0._DSM` definition or namespace collision.
5. Confirm the SSDT6 external reference resolves as expected.
6. Only after static validation, copy the rebuilt AML into `EFI/OC/ACPI/SSDT-UHD630.aml`; keep it disabled until machine testing.
7. Test boot, IGPU recognition, acceleration, internal panel, brightness, sleep/wake, and HDMI behavior on the target laptop.

## Hardware limitation

The physical HDMI connector is reported to be wired through the NVIDIA dGPU. An UHD 630 property SSDT cannot reroute that connector or supply a macOS driver for the GTX 1050 Ti. Do not remove `-wegnoegpu` as part of this work.

## Changed files

- `Research/Graphics/UHD630/SSDT-UHD630.dsl` — corrected source.
- `Research/Graphics/UHD630/ACPI_AUDIT.md` — this audit.
- `Research/Graphics/UHD630/README.md` — current state and safety notes.
- `.github/workflows/validate-uhd630-ssdt.yml` — reproducible CI compile/round-trip check.

No compiled AML is claimed or delivered by this change.
