# EDR2 Galaga Carrier | PCB fabrication candidate

Upload only **[EDR2-Galaga-Carrier-91309f9-U4fix-Gerbers.zip](EDR2-Galaga-Carrier-91309f9-U4fix-Gerbers.zip)** for PCB fabrication. The other ZIP contains the editable EasyEDA project and final CAM legend layers. No order has been placed.

Use 2 layers, FR-4, 1.6 mm thickness, 1 oz copper, HASL, solder mask on both sides and white legends on both sides. Order PCB only for hand assembly. The closed outline measures 96 x 70 mm with 4 mm radius corners. The drill files contain 142 plated component holes, 3 plated vias, 5 unplated 3.2 mm mounting holes and 2 unplated 2.2 mm module holes. The plated file already includes the vias.

## Revision and orientation

This candidate is based on commit `91309f94b30c2dfc5f75a3f4076d903a46852baa`. The corrected project is in [the EasyEDA source archive](EDR2-Carrier-U4fix-EasyEDA-source.zip). It is a separate variant and has not been bench-tested.

The original U4 pad order was mirrored for bottom mounting. The candidate reverses the pad order within each row, reroutes the nearby power and I2C connections, moves one GND via and updates the pin 1 mark. The logical pin assignments are unchanged. The ground pours on both layers were rebuilt and the EDR2 badge converted from the embedded bitmap to top legend polygons.

**With the solder side facing you and J4 along the bottom, U4 pin 1 is at the lower right of the chip.** Match the package dot to the printed dot. This supersedes the original assembly guide for this variant. Fit U4 (24LC02B/SN) and C12 (0805) on the bottom. The pin positions in that view are as follows.

| Left column | Right column |
|---|---|
| 5 SDA | 4 GND |
| 6 SCL | 3 GND |
| 7 GND (WP) | 2 GND |
| 8 +3.3 V | 1 GND (dot) |

[Microchip 24LC02B pin diagrams and functions](https://ww1.microchip.com/downloads/en/DeviceDoc/24AA02-24LC02B-24FC02-Data-Sheet-20001709L.pdf)

## Verification

EasyEDA Pro 4.1.128 reported no issues across 126 DRC items. After export, resistor legend strokes were shortened, the U4 and C12 outlines were inset or trimmed, and the C12 label was moved off its pad. Copper, masks, paste, outline and drill data match the corrected native export byte for byte.

An independent geometry check of the final Gerbers against the exported pin list found no opens or shorts across 152 component pins, including 36 multi-pin nets. All three vias connect to GND. Both legends clear all mask apertures. The [preview](Gerber-preview.svg) depicts the actual fabrication layers with illustrative colors. Verify connector orientation and mechanical fit before committing to production. No fabricator DFM review or hardware test was performed.

Gerber ZIP SHA-256
`8b94aff1332617c2173468866ceebbde53b41692923abb514b7e44e6bb903e57`
