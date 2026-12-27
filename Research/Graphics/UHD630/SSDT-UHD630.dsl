/*
 * SSDT-UHD630 — MSI GF63 Thin 9RCX
 *
 * This table extends the firmware-defined device at \_SB.PCI0.GFX0.
 * It must remain disabled in OpenCore until compiled with ACPICA iasl,
 * disassembled again, and tested on the target machine.
 */
DefinitionBlock ("", "SSDT", 2, "MSI_NB", "UHD630", 0x00000000)
{
    External (\_SB.PCI0.GFX0, DeviceObj)

    Scope (\_SB.PCI0.GFX0)
    {
        Method (_DSM, 4, Serialized)
        {
            /*
             * Function 0 query: advertise support for function 1.
             * Property payload is otherwise kept equivalent to the
             * existing DeviceProperties values.
             */
            If (LEqual (Arg2, Zero))
            {
                Return (Buffer (One) { 0x03 })
            }

            Return (Package (0x24)
            {
                "AAPL,slot-name", "Internal@0,2,0",
                "device_type", "VGA compatible controller",

                "disable-agdc",
                Buffer (0x04) { 0x01, 0x00, 0x00, 0x00 },

                "enable-backlight-registers-alternative-fix",
                Buffer (0x04) { 0x01, 0x00, 0x00, 0x00 },

                "enable-backlight-smoother",
                Buffer (0x04) { 0x01, 0x00, 0x00, 0x00 },

                "framebuffer-con1-busid",
                Buffer (0x04) { 0x02, 0x00, 0x00, 0x00 },

                "framebuffer-con1-enable",
                Buffer (0x04) { 0x01, 0x00, 0x00, 0x00 },

                "framebuffer-con1-index",
                Buffer (0x04) { 0x02, 0x00, 0x00, 0x00 },

                "framebuffer-con1-type",
                Buffer (0x04) { 0x00, 0x08, 0x00, 0x00 },

                "framebuffer-con2-busid",
                Buffer (0x04) { 0x00, 0x00, 0x00, 0x00 },

                "framebuffer-con2-enable",
                Buffer (0x04) { 0x01, 0x00, 0x00, 0x00 },

                "framebuffer-con2-flags",
                Buffer (0x04) { 0x20, 0x00, 0x00, 0x00 },

                "framebuffer-con2-index",
                Buffer (0x04) { 0xFF, 0xFF, 0xFF, 0xFF },

                "framebuffer-con2-pipe",
                Buffer (0x04) { 0x00, 0x00, 0x00, 0x00 },

                "framebuffer-con2-type",
                Buffer (0x04) { 0x01, 0x00, 0x00, 0x00 },

                "framebuffer-patch-enable",
                Buffer (0x04) { 0x01, 0x00, 0x00, 0x00 },

                "framebuffer-portcount",
                Buffer (0x04) { 0x02, 0x00, 0x00, 0x00 },

                "rps-control",
                Buffer (0x04) { 0x01, 0x00, 0x00, 0x00 }
            })
        }
    }
}
