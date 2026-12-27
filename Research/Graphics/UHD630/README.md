# UHD 630 ACPI extraction — Tahoe research

Status: BLOCKED pending a machine-specific ACPI dump.

## Current findings

- Target PCI function is Intel IGPU at PCI 00:02.0 (PciRoot(0x0)/Pci(0x2,0x0)).
- Current config.plist injects IGPU properties through OpenCore DeviceProperties.
- Existing ACPI set contains SSDT-NoHybGfx.aml, but no DSDT/SSDT source dump is present in the repository.
- SSDT-NoHybGfx.aml targets the PEGP path (discrete GPU power management/disable logic); it is not an IGPU property table.
- The ACPI namespace path for IGPU and whether the OEM DSDT already defines an IGPU._DSM method have not yet been verified.

## Why no AML is shipped yet

An AML compiled against an assumed path or with a duplicate _DSM method can cause ACPI namespace conflicts or prevent boot. A correct SSDT must be built against the actual firmware namespace. The current repo does not contain the required DSDT dump, and the AML compiler (iasl) is not available in this execution environment.

## Planned implementation

1. Obtain the machine's ACPI dump (at minimum DSDT; preferably all tables) from the exact GF63 9RCX firmware revision.
2. Decompile and verify the IGPU device path, existing _DSM, _STA, _INI, and related methods.
3. Build SSDT-UHD630.dsl with only the properties that can safely move from OpenCore DeviceProperties.
4. Compile with ACPICA iasl, inspect compiler output, decompile the resulting AML again, and validate namespace/method collisions.
5. Keep the table disabled until boot testing confirms IGPU detection, acceleration, brightness, sleep/wake, and internal display.
6. Only after successful tests consider removing duplicated IGPU keys from DeviceProperties.

## Scope

This table is for IGPU ACPI property injection only. It cannot redirect a physical HDMI connector wired to the NVIDIA dGPU, provide a missing NVIDIA graphics driver, or replace WhateverGreen framebuffer patching.

No changes have been made to EFI/OC/config.plist or existing ACPI binaries.
