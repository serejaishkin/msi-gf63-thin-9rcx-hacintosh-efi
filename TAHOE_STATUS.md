# macOS Tahoe (26.x) branch status

This branch is a Tahoe migration workspace based on `main`. OpenCore core has been updated to 1.0.8 RELEASE.

## Target
- macOS: Tahoe 26.x
- Darwin kernel: 25.x
- Wi-Fi card: Intel AX210
- iGPU: Intel UHD 630 (Coffee Lake)
- dGPU: NVIDIA Optimus GPU is intended to remain disabled via `-wegnoegpu`.

## Done in this update
- OpenCore 1.0.8 RELEASE binaries applied as one version-matched set:
  - OpenCore.efi, BOOTx64.efi, OpenRuntime.efi, OpenCanopy.efi,
    ResetNvramEntry.efi, ToggleSipEntry.efi, CleanNvram.efi and the rest of
    EFI/OC/Drivers and EFI/OC/Tools.
- All EFI binaries originate from a single OpenCorePkg 1.0.8 RELEASE archive.
- config.plist unchanged in structure; legacy Wi-Fi/BT/audio remain gated at
  Darwin 24.99.99.

## UHD 630 ACPI audit
- OEM `_DSM` already exists on `\\_SB.PCI0.GFX0` in firmware SSDT1.
- Do not add a second `_DSM`; all 18 framebuffer/backlight properties remain in
  OpenCore `DeviceProperties`.
- The old 662-byte `Research/Graphics/UHD630/SSDT-UHD630.aml` prototype is unsafe
  (root-level duplicate GFX0 and duplicate _DSM); do not use it.
- A 74-byte empty-scope placeholder is retained under `Research/Graphics/UHD630/ACPI-Audit/`
  for audit purposes only. It is not in `EFI/OC/ACPI` and must not be enabled.
- `SSDT-UHD630.aml` remains a disabled config placeholder. The CI workflow is
  intended to recompile the reconstructed source and re-audit the OEM tables.

## Required before testing / release
- Kext binaries (Lilu, VirtualSMC, WhateverGreen, etc.) still inherited from main
  and must be replaced with verified Tahoe-compatible builds.
- AX210 Wi-Fi: dedicated Tahoe build required.
- AX210 Bluetooth: Tahoe-tested build required.
- Analog audio: AppleALC needs AppleHDA (removed in Tahoe) — separate solution.
- UHD 630 / HDMI: retain connector patches; verify from IORegistry.
- Final validation: ocvalidate (macOS-only tool) must be run on the final plist.

## Important
Do not install this branch as the only boot EFI yet.
