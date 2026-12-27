/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20250807 (32-bit version)
 * Copyright (c) 2000 - 2025 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of Research/Graphics/UHD630/SSDT-UHD630.aml
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x00000296 (662)
 *     Revision         0x02
 *     Checksum         0x19
 *     OEM ID           "MSI_NB"
 *     OEM Table ID     "UHD630"
 *     OEM Revision     0x00000000 (0)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20250807 (539297799)
 */
DefinitionBlock ("", "SSDT", 2, "MSI_NB", "UHD630", 0x00000000)
{
    Device (GFX0)
    {
        Name (_ADR, 0x00020000)  // _ADR: Address
        Method (_DSM, 4, Serialized)  // _DSM: Device-Specific Method
        {
            Name (PKG, Package (0x24)
            {
                "AAPL,slot-name", 
                "Internal@0,2,0", 
                "device_type", 
                "VGA compatible controller", 
                "disable-agdc", 
                Buffer (0x04)
                {
                     0x01, 0x00, 0x00, 0x00                           // ....
                }, 

                "enable-backlight-registers-alternative-fix", 
                Buffer (0x04)
                {
                     0x01, 0x00, 0x00, 0x00                           // ....
                }, 

                "enable-backlight-smoother", 
                Buffer (0x04)
                {
                     0x01, 0x00, 0x00, 0x00                           // ....
                }, 

                "framebuffer-con1-busid", 
                Buffer (0x04)
                {
                     0x02, 0x00, 0x00, 0x00                           // ....
                }, 

                "framebuffer-con1-enable", 
                Buffer (0x04)
                {
                     0x01, 0x00, 0x00, 0x00                           // ....
                }, 

                "framebuffer-con1-index", 
                Buffer (0x04)
                {
                     0x02, 0x00, 0x00, 0x00                           // ....
                }, 

                "framebuffer-con1-type", 
                Buffer (0x04)
                {
                     0x00, 0x08, 0x00, 0x00                           // ....
                }, 

                "framebuffer-con2-busid", 
                Buffer (0x04)
                {
                     0x00, 0x00, 0x00, 0x00                           // ....
                }, 

                "framebuffer-con2-enable", 
                Buffer (0x04)
                {
                     0x01, 0x00, 0x00, 0x00                           // ....
                }, 

                "framebuffer-con2-flags", 
                Unicode (" "), 
                "framebuffer-con2-index", 
                Buffer (0x04)
                {
                     0xFF, 0xFF, 0xFF, 0xFF                           // ....
                }, 

                "framebuffer-con2-pipe", 
                Buffer (0x04)
                {
                     0x00, 0x00, 0x00, 0x00                           // ....
                }, 

                "framebuffer-con2-type", 
                Buffer (0x04)
                {
                     0x01, 0x00, 0x00, 0x00                           // ....
                }, 

                "framebuffer-patch-enable", 
                Buffer (0x04)
                {
                     0x01, 0x00, 0x00, 0x00                           // ....
                }, 

                "framebuffer-portcount", 
                Buffer (0x04)
                {
                     0x02, 0x00, 0x00, 0x00                           // ....
                }, 

                "rps-control", 
                Buffer (0x04)
                {
                     0x01, 0x00, 0x00, 0x00                           // ....
                }
            })
            Return (PKG) /* \GFX0._DSM.PKG_ */
        }
    }
}

