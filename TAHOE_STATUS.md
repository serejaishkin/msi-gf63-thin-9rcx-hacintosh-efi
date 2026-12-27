# macOS Tahoe (26.x) branch status

This branch is a Tahoe migration workspace based on `main`. It is **not yet a boot-ready Tahoe EFI**.

## Target

- macOS: Tahoe 26.x
- Darwin kernel: 25.x
- Wi-Fi card: Intel AX210
- iGPU: Intel UHD 630 (Coffee Lake)
- dGPU: NVIDIA Optimus GPU is intended to remain disabled via `-wegnoegpu`.

## Changes in this first migration commit

- Kept the existing machine-specific ACPI and UHD 630 framebuffer properties unchanged. HDMI connector data must not be rewritten without an IORegistry dump from this laptop.
- Removed `alcid=11` from Tahoe boot arguments. Tahoe no longer ships `AppleHDA.kext`; AppleALC alone does not restore analog codec audio on Tahoe.
- Capped the existing AppleALC 1.8.4, IntelBluetoothFirmware 2.4.0, IntelBTPatcher 2.4.0 and AirportItlwm 2.3.0 entries at Darwin 24.99.99. These old binaries must not be injected into Darwin 25.
- Kept the original `main` branch untouched.

## Required before testing / release

The following binaries in `EFI/OC` are inherited from `main` and have **not** been replaced in this commit:

- OpenCore.efi, BOOTx64.efi, OpenRuntime.efi, OpenCanopy.efi and other EFI drivers/resources.
- Lilu 1.6.7, VirtualSMC 1.3.3, WhateverGreen 1.6.6 and AppleALC 1.8.4.
- Intel Wi-Fi and Bluetooth kext bundles, plus the remaining third-party kexts.

They must be replaced with verified Tahoe-compatible builds, with all binaries from a matching OpenCore release kept together. The stable OpenCore 1.0.8 release is a suitable baseline; run its matching `ocvalidate` against the final plist.

## Tahoe compatibility blockers

1. **Core boot stack:** update OpenCore and its EFI drivers/resources as one version-matched set, then validate the plist with the same release's `ocvalidate`.
2. **Lilu / WhateverGreen / VirtualSMC:** replace the old binaries with releases that explicitly support macOS 26.
3. **AX210 Wi-Fi:** the upstream AirportItlwm 2.3.0 bundle in this repository is not a Tahoe build. Add a dedicated Tahoe build only after checking its supported device IDs and release provenance. Do not silently substitute an unrelated fork.
4. **AX210 Bluetooth:** current IntelBluetoothFirmware/IntelBTPatcher binaries are upstream 2.4.0. A Tahoe-tested build is required before re-enabling them.
5. **Analog audio:** AppleALC requires AppleHDA, which Tahoe removed. Choose and document a tested Tahoe audio implementation before re-enabling analog audio.
6. **UHD 630 / HDMI:** retain the current connector patches for now. Verify connector index, bus ID, pipe and type from IORegistry before changing or consolidating them.
7. **Final validation:** verify every enabled Kernel Add entry has a matching bundle, executable and Info.plist; run ProperTree snapshot and matching `ocvalidate`; test from a USB EFI with the existing working EFI backed up.

## Important

This commit only isolates known legacy Wi-Fi, Bluetooth and analog-audio kexts from Darwin 25 and removes the obsolete `alcid=11` boot argument. It does **not** claim Tahoe boot, Wi-Fi, Bluetooth, audio, sleep or HDMI functionality. Do not install this branch as the only boot EFI yet.
