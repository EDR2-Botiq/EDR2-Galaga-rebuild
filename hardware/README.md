# Carrier PCB — JLCPCB fabrication and hand assembly

> **Before ordering**, review the [U4-corrected fabrication candidate](fab/91309f9-U4fix/README.md). The project below has a mirrored bottom-side EEPROM footprint. The candidate includes corrected Gerbers, a separate EasyEDA project and updated pin 1 instructions. It has not been bench-tested.

Open the [EasyEDA Pro project](<Galaga Rebuild/Galaga Rebuild.eprj3>) and select **Carrier → EDR2 Galaga Carrier**. The 17-component board has a two-position screw terminal at J5. The board is ordered PCB-only from JLCPCB and hand-assembled; nothing is machine-placed.

From revision 15 onward the EEPROM (U4) is a surface-mount 24LC02B/SN in SOIC-8 soldered on the copper side, the board is fabbed by JLCPCB as a 2-layer PCB, and the earlier hand-etch laser artwork has been removed from the repository.

## Ordering the PCB from JLCPCB

1. Open the PCB **EDR2 Galaga Carrier** in the EasyEDA Pro project.
2. Run **Fabrication → PCB Fabrication File (Gerber)** and let EasyEDA generate the Gerber package.
3. Upload the package to JLCPCB and order **PCB only** — no SMT assembly.

| Parameter | Value |
|---|---|
| Size | 96 × 70 mm (outline with 4 mm corner radii is in the Gerbers) |
| Layers | 2. Both layers carry a GND pour, stitched together through the plated GND pins; signal traces stay on the bottom (solder) side. |
| Material | FR-4, 1.6 mm, 1 oz copper |
| Minimum trace / clearance | 0.3048 mm (12 mil) |
| Holes | Plated through holes for all parts; the five M3 and two Tang mechanical holes are NPTH and stay unplated |
| Surface finish | HASL (lead-free or leaded) |
| Solder mask | Both sides |
| Silkscreen | Component legend, EDR2 badge and credit line on the top side; U4 pin-1 dot and the pin-1 legend on the bottom (copper) side |
| Assembly | None — hand solder everything |

The component-side legend reads `EDR2 / 2 LAYER / USB POWER`. The EDR2 badge is printed as white silkscreen (artwork source `hardware/edr21EDR2 Logo Black@4x.png`) at the top-left corner, and the credit text `Community Rebuild - Galaga` / `A project by EDR²` runs rotated 90° clockwise down the left edge beside USB-C, clear of the Tang Nano 9K module. With J5 at the bottom and the copper facing you, SWB is on the left, SWA on the right and J4 runs across the bottom.

## Parts to source separately

| Ref | Part | Notes |
|---|---|---|
| U4 | Microchip 24LC02B/SN, SOIC-8 (150 mil body) | 2 Kbit I²C EEPROM, address `0x50`. Any pin-compatible SOIC-8 I²C 2 Kbit EEPROM (for example AT24C02C-SSHM-B or M24C02-WMN6T) fits the same footprint because A0–A2 and WP are grounded. |
| R2, R4, R6, R8, R10, R12, R14, R16 | 330 Ω, 1/4 W metal film, axial | |
| R56, R57 | 4.7 kΩ, 1/4 W metal film, axial | I²C pull-ups |
| C12 | 100 nF, 50 V, X7R, 0805 (e.g. Samsung CL21B104KBCNNNC) | Soldered on the copper side next to U4 |
| J3 | Two 24-position, 2.54 mm socket strips | The Tang plugs in; dry-fit first |
| J4 | 40-pin, 2.54 mm shrouded IDC header (2×20, keyed) | Deck ribbon |
| J5 | Two-position, 5.08 mm screw terminal, side entry | Coin input |
| SWA, SWB | 8-position DIP switch, 2.54 mm pitch (e.g. DS-08RP) | |
| — | Sipeed Tang Nano 9K module | USB-C power, HDMI out |
| — | 5 × M3 standoffs and screws | |

## Mounting the compact carrier

The board is 96 × 70 mm. J3, J4 and the lower pair of mounting holes retain their positions relative to the bottom edge. MH1, MH2 and MH5 moved 21 mm toward that edge. The Gerbers include the current hole positions for the upper standoffs.

Measure from the left and bottom edges on the component side with J4 at the bottom.

| Mounting hole | X (mm) | Y (mm) |
|---|---:|---:|
| MH1 | 91.00 | 63.20 |
| MH2 | 5.00 | 63.20 |
| MH3 | 91.00 | 7.38 |
| MH4 | 5.00 | 7.38 |
| MH5 | 36.59 | 62.23 |

## Assembly

Fit the through-hole parts on the bare side and solder on the copper side, except U4 and C12, which sit on the copper side itself. The top-side silkscreen marks every component; U4's pin-1 dot and the pin-1 legend are on the bottom (copper) silkscreen. Fit R2, R4, R6, R8, R10, R12, R14 and R16 as 330 Ω, R56 and R57 as 4.7 kΩ, and C12 as a 100 nF 0805 beside U4. Use two 24-position socket strips for J3. Dry-fit the Tang and both cables before soldering the sockets.

Soldering U4 (SOIC-8): place the chip on the copper side with pin 1 toward the top-left, next to R57 — the dot and the `1` legend on the copper silkscreen mark the corner. Tack one pad, align the other seven, then drag-solder the row and clean the joints. C12 sits to its right and R56/R57 above; fit those first so the EEPROM can sit flat.

Power the Tang through USB-C. J3 pad 25 supplies 3.3 V to the carrier and pad 26 is ground. Check for shorts across these pads before inserting the module. Audio goes through HDMI. J4 carries the passive deck controls and ground.

## J5 coin input

J5 sits to the right of J4, below the HDMI cable path. Face the wire openings toward the right edge. The pad pair is centred 89.42 mm from the left edge and 17.50 mm from the bottom edge. Pin 1 (COIN) is the lower pad and pin 2 (GND) is the upper pad. The current Gerbers already include the final J5 and R16 positions.

Fit a two-position, 5.08 mm pitch through-hole screw terminal with side entry facing the right edge. The footprint allows a 10.4 × 9.65 mm body with 1.4 mm plated holes. With J4 at the bottom and the components facing you, the lower terminal is pin 1.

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
