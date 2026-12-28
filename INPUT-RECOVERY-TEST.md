# Input / USB recovery test (MSI GF63 Thin 9RCX)

This is a **test-only branch**. The production `tahoe` branch is unchanged.

## Changes in this branch

- Added `VoodooI2CHID.kext` to `Kernel -> Add`, immediately after `VoodooI2C.kext`. The bundle exists in EFI but was not being injected by the previous config.
- Kept `VoodooI2C.kext` enabled.
- Kept `VoodooPS2Controller.kext` enabled. Its nested `VoodooPS2Keyboard`, `VoodooPS2Mouse`, and `VoodooPS2Trackpad` plugins are inside the parent bundle and are loaded through it; do not add them as separate top-level kext entries.
- Temporarily disabled `USBToolBox.kext` and `UTBMap.kext` to test native macOS XHCI enumeration without the custom port map.
- Kept `XhciPortLimit = false`. Do not enable the legacy port-limit quirk on Tahoe.

## Test procedure

1. Keep a copy of the currently bootable EFI before testing.
2. Test this branch from a USB EFI first; do not overwrite the only working EFI.
3. Check the built-in keyboard at the OpenCore picker and again in macOS.
4. Test a USB keyboard or mouse in each physical USB-A port. Test USB-C separately if available.
5. If USB works with this branch, the old USBToolBox/UTBMap pairing or its port map is implicated. Rebuild the map from a fresh port inventory, then re-enable both kexts together.
6. If USB still does not work, do not randomly change port numbers. Collect an IORegistry/USB inventory and verify the actual XHCI ACPI device name and PCI path.

## Important limits

This config is a controlled fallback test, not proof that every physical port will work. With custom mapping disabled, Tahoe's native XHCI enumeration may expose only a subset of controller ports. The actual result must be tested on the laptop.

The PS/2 controller was already enabled in the original config. Adding VoodooI2CHID addresses the missing I2C-HID injection, but it does not prove that the built-in keyboard is PS/2 or that the trackpad is I2C. If the keyboard remains dead, inspect the ACPI keyboard device and IORegistry before adding renames or patches.
