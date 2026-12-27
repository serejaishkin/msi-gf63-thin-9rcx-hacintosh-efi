/*
 * SSDT-UHD630-FIXED — MSI GF63 Thin 9RCX
 *
 * Deliberately empty namespace extension.
 * The firmware already defines \\_SB.PCI0.GFX0._DSM in OEM SSDT1.
 * Do not add a second _DSM or move framebuffer properties into this table.
 *
 * This table is a compiled structural placeholder only; it has no
 * functional payload and should remain disabled / out of the production EFI.
 */
DefinitionBlock ("", "SSDT", 2, "MSI_NB", "UHD630", 0x00000000)
{
    External (_SB_.PCI0.GFX0, DeviceObj)

    Scope (\\_SB.PCI0.GFX0)
    {
    }
}
