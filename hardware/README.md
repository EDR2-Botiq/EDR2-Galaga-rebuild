# Single-sided DIY carrier

Open the [EasyEDA Pro project](<Galaga Rebuild/Galaga Rebuild.eprj3>) and select **Carrier → EDR2 Galaga Carrier**. The 17-component board has a two-position screw terminal at J5. Use the [laser files](laser/) and [component placement map](laser/assembly.png) for this revision.

## Laser setup

All four SVGs use a 96 × 70 mm page. The copper, mask and drill files show the solder side. The text file shows the component side. **Do not mirror any file.** The EasyEDA outline has 4 mm corner radii. The copper artwork already stops 0.5 mm inside that outline.

1. Register the blank against fixed stops. Import [01-remove-copper.svg](laser/01-remove-copper.svg) at 1:1 in millimetres. Use filled engraving. Black removes copper. This is an isolation layout: the laser cuts a 0.25 mm channel around every signal trace and pad, a 0.5 mm margin along the board edge and thermal-relief gaps around the ground pads. All other copper stays as a ground plane that joins the ground traces. The EasyEDA PCB has the matching GND pour on the bottom layer (0.254 mm clearance, thermal-relief pads, 0.5 mm edge margin). About 9% of the blank is removed. Check the preview for filled artwork with the internal cutouts preserved.
2. Check a scrap coupon for 0.305 mm traces and 0.25 mm isolation channels (nominal artwork dimensions before laser compensation). Check isolation between each signal and the ground plane, and continuity of every trace, before applying mask.
3. Apply the solder mask and register [02-open-mask.svg](laser/02-open-mask.svg) to the same page origin. Ablate the 152 black disks to expose the pads. Each opening extends 0.102 mm beyond its pad. If the importer crops to visible objects, position the mask artwork’s upper-left bound at X 4.0614 mm, Y 2.1103 mm from the blank’s upper-left corner. J4 pin 1 is at X 27.150 mm, Y 61.132 mm in both passes.
4. Use the [drill guide](laser/drill-guide.svg) for mechanical drilling. The circles show nominal diameters. Keep the same page origin and verify the fit of the actual leads. All holes are unplated. The two mechanical holes at J3 and five standoff holes have no solder-mask openings.
5. Flip the board left to right, keeping the same edge at the top. Register [03-component-text.svg](laser/03-component-text.svg) on the bare component side at 1:1. The black letter outlines are filled paths. If your software crops to the artwork, place its upper-left corner at X 7.407 mm, Y 1.028 mm from the upper-left board corner. Check that SWB is on the left, SWA on the right and J4 at the bottom before marking.

| Drill diameter | Count | Positions |
|---|---:|---|
| 0.70 mm | 20 | Axial resistors |
| 0.813 mm | 16 | SWA and SWB pins 9–16 |
| 0.90 mm | 10 | U4 and C12 |
| 1.00 mm | 64 | J3 and SWA/SWB pins 1–8 |
| 1.10 mm | 40 | J4 |
| 1.40 mm | 2 | J5 screw terminal |
| 2.20 mm | 2 | Tang mechanical holes |
| 3.20 mm | 5 | M3 standoffs |

## Mounting the compact carrier

The board is 96 × 70 mm. J3, J4 and the lower pair of mounting holes retain their positions relative to the bottom edge. MH1, MH2 and MH5 moved 21 mm toward that edge. Use the new drill guide for the upper standoffs.

Measure from the left and bottom edges on the component side with J4 at the bottom.

| Mounting hole | X (mm) | Y (mm) |
|---|---:|---:|
| MH1 | 91.00 | 63.20 |
| MH2 | 5.00 | 63.20 |
| MH3 | 91.00 | 7.38 |
| MH4 | 5.00 | 7.38 |
| MH5 | 36.59 | 62.23 |

## Assembly

Fit parts on the bare side and solder on the copper side. The [placement map](laser/assembly.png) marks pin 1 in orange. Fit R2, R4, R6, R8, R10, R12, R14 and R16 as 330 Ω, R56 and R57 as 4.7 kΩ, and C12 as 100 nF. Use two 24-position socket strips for J3. Dry-fit the Tang and both cables before soldering the sockets.

Power the Tang through USB-C. J3 pad 25 supplies 3.3 V to the carrier and pad 26 is ground. Check for shorts across these pads before inserting the module. Audio goes through HDMI. J4 carries the passive deck controls and ground.

## J5 coin input

J5 sits to the right of J4, below the HDMI cable path. Face the wire openings toward the right edge. The pad pair is centred 89.42 mm from the left edge and 17.50 mm from the bottom edge. Pin 1 (COIN) is the lower pad and pin 2 (GND) is the upper pad. Use the revised copper, mask and drill files together because both J5 and R16 moved.

Fit a two-position, 5.08 mm pitch through-hole screw terminal with side entry facing the right edge. The footprint allows a 10.4 × 9.65 mm body with 1.4 mm lead holes. Check the actual part against the drill guide. With J4 at the bottom and the components facing you, the lower terminal is pin 1.

| J5 | Mechanical coin switch or pushbutton | Electronic coin acceptor or NFC reader |
|---|---|---|
| 1 COIN | Normally open (NO) | 3.3 V compatible open-collector or open-drain pulse |
| 2 GND | Common (COM) | Signal ground |

Use a momentary contact. The FPGA pulls the signal high and R16 connects it to pin 57. A closure to ground inserts one coin by default. Holding the contact closed gives one event. Allow at least 10 ms closed, 10 ms released and 250 ms between accepted closures. Set electronic acceptors to one pulse per coin. Power the acceptor separately. Keep 5 V and 12 V off J5. Use an isolated contact interface for a voltage-output acceptor.

## Direct DIP connections

Leave the microSD slot and LCD connectors empty. SWB uses the four microSD signals. Both banks close to ground and use 3.3 V internal pull-ups. Switch 1 maps to bit 0. Power up or press S1 to apply changes.

| Signal | J3 pads in switch order | FPGA package pins |
|---|---|---|
| SWA 1–8, core dip_b | 39, 38, 13, 14, 15, 18, 30, 29 | 77, 76, 40, 35, 41, 53, 48, 49 |
| SWB 1–8, core dip_a | 48, 1, 2, 3, 4, 7, 8, 10 | 63, 38, 37, 36, 39, 27, 28, 30 |
| U4 SCL, SDA | 27, 28 | 32, 31 |

For factory settings turn on SWA 1, 2, 3, 5, 8 and SWB 3, 5, 6, 7, 8. Leave the other switches off. With no switches fitted, both banks read zero. Use the matching direct-input FPGA build.
