# ACPI audit — SSDT-UHD630 (MSI GF63 Thin 9RCX)

## Current status

**SOURCE CORRECTED; AML BUILD AND MACHINE VALIDATION BLOCKED.**

The corrected ASL source is in `SSDT-UHD630.dsl`. Do not enable or install the existing
`SSDT-UHD630.aml`: it is an earlier prototype and its disassembly shows a root-level
`Device (GFX0)`, not an extension of the firmware device at `\\_SB.PCI0.GFX0`.

## Firmware namespace

The supplied machine ACPI archive is `ACPI.zip` (BIOS E16R3IMS.309, dated 2020-03-26).
The prior ACPI namespace inspection identified the Intel graphics device as
`\\_SB.PCI0.GFX0`, PCI address 00:02.0. The ACPI namespace path is not the same
thing as the OpenCore PCI path `PciRoot(0x0)/Pci(0x2,0x0)`.

The current audit notes report no OEM `_DSM`, `_INI`, or `_STA` on GFX0, but this
must be reconfirmed by a fresh full disassembly of the supplied DSDT and all SSDTs
before enabling the new table. The archive contains binary ACPI tables; this runtime
does not currently have ACPICA `iasl`, so a new independent full disassembly and
namespace-collision check could not be completed here.

## Corrections made to ASL source

1. Replaced the erroneous root-level `Device (GFX0)` declaration with
   `External (\\_SB.PCI0.GFX0, DeviceObj)` and
   `Scope (\\_SB.PCI0.GFX0)`. This targets the firmware-defined device rather
   than creating a second device at the ACPI root.
2. Replaced the incorrect `Unicode (" ")` value for
   `framebuffer-con2-flags` with a four-byte buffer:
   `20 00 00 00`.
3. Preserved the values found in the current OpenCore DeviceProperties block,
   including the second connector's bus ID, flags, index, pipe and type.
4. Added the conventional function-0 query response to `_DSM`; the property
   package is returned for other function requests.

## Property scope

The source contains 18 key/value pairs. It intentionally does not invent an
`AAPL,ig-platform-id`: that key was not present in the inspected IGPU
DeviceProperties block. Confirm the full config before making any claim that it
is absent from every possible injection source.

## Existing AML assessment

The existing 662-byte AML binary is not accepted as a release artifact. Its
embedded ASL disassembly shows a top-level `Device (GFX0)` and therefore does
not match the corrected namespace scope. The binary's raw payload does encode
`framebuffer-con2-flags` as a four-byte buffer `20 00 00 00`; the old DSL
disassembly's `Unicode (" ")` representation is inconsistent with those bytes.
The binary must be regenerated from the corrected DSL, not hand-patched.

## OpenCore safety state

- `SSDT-UHD630.aml` remains `Enabled = false` in `EFI/OC/config.plist`.
- IGPU DeviceProperties remain intact; no keys were removed.
- Boot argument `-wegnoegpu` remains unchanged.
- `csr-active-config` remains `AAAAAA==` (SIP fully enabled).
- No existing ACPI table or other kext/config entry was changed.

## Required before any AML can be approved

1. Run ACPICA `iasl` against the corrected DSL using the actual firmware DSDT
   and every SSDT as external namespace context.
2. Resolve all compiler errors and investigate every warning.
3. Disassemble the resulting AML again and verify the full path
   `\\_SB.PCI0.GFX0._DSM`, package contents, and buffer bytes.
4. Check for duplicate `_DSM` definitions across DSDT/SSDTs.
5. Put the rebuilt AML in `EFI/OC/ACPI/SSDT-UHD630.aml` only after successful
   compilation and static checks; keep it disabled until machine testing.
6. Test boot, IGPU recognition, acceleration, internal panel, brightness,
   sleep/wake, and HDMI behavior on the target laptop.

## Hardware limitation

The physical HDMI connector is reported to be wired through the NVIDIA dGPU.
An UHD 630 property SSDT cannot reroute that connector or supply a macOS driver
for the GTX 1050 Ti. Do not remove `-wegnoegpu` as part of this work.

## Changed files

- `Research/Graphics/UHD630/SSDT-UHD630.dsl` — corrected source.
- `Research/Graphics/UHD630/ACPI_AUDIT.md` — this audit.

No compiled AML is claimed or delivered by this change.
