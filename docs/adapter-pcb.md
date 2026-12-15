# Carrier board ("deck-to-9K" baseboard)

Goal: one neat, mountable board that replaces the dead main board mechanically
and electrically. The Tang Nano 9K plugs onto it; the cabinet's original
40-pin IDC deck plug, power, and speakers plug into it. No cutting, fully
reversible, stock-looking install for public display.

The live [EasyEDA Pro project](../hardware/README.md) has five schematic
sheets. See [tool setup](easyeda-mcp.md) for editor access.

**Fabrication: JLCPCB** (EasyEDA exports go straight to JLCPCB ordering).
Proposed fab specs:

| Parameter | Value | Why |
|-----------|-------|-----|
| Layers | 2 | Nothing needs more |
| Material / thickness | FR-4, 1.6 mm | Standard, sturdy for a machine that gets touched |
| Copper | 1 oz | Fine for our currents (worst rail ~2 A on the buck output) |
| Surface finish | ENIG | Public machine longevity, flat pads for the socketed modules |
| Solder mask | Black | Matches the Arcade1Up cab internals; silkscreen white |
| Min trace/space | 6/6 mil default | No high-speed constraints on this board |
| Quantity | 5 | Public machine = spares on the shelf |

## Current carrier schematic

The [HDMI monitor](display.md) handles video and audio and has its own
power supply. The v1 schematic still includes the display driver and
audio options below. **Leave the rows marked DNP unpopulated** for the
HDMI build. Pad numbers run from 1 upwards. The design mixes through-hole
connectors with surface-mount protection components.

| Ref | Connection | Pad order or function |
|---|---|---|
| J1 | Cabinet brick via barrel-to-terminal pigtail | 1 = positive 11–13 V, 2 = return. Verify the barrel polarity with a meter. |
| J2 | LCD driver supply (DNP) | 1 = protected 12 V, 2 = GND. Downstream of F1 and D1. |
| J6 / J7 | Off-board LM2596 buck | J6 = IN+, IN−. J7 = OUT+, OUT−. Wire both pairs to the module and set 5.0 V under load before fitting the Tang or amp. |
| JP2 | Tang supply shunt | Fit for cabinet power. Remove before attaching powered USB-C. D2 blocks reverse current into the buck. |
| J3 | Removable Tang Nano 9K | Physical pads below. The Tang provides the 3.3 V pull-up and reader supply. |
| J4 | Keyed 40-pin deck ribbon | IDC 14 and 18 are GND. Unassigned contacts, including IDC 29–32, are left open. |
| J5 | NFC pulse interface | 1 = 3.3 V, 2 = GND, 3 = active-low open-drain pulse from the external reader controller. A bare PN532 needs a controller to decode a tap. Verify available 3.3 V current for the chosen reader. |
| J8 | Off-board PAM8403 power (DNP) | 1 = regulated 5 V, 2 = GND. |
| J9 | Deck rocker dry contacts | Pins 1/2 reach IDC 35/36 for an external low-current enable circuit. The stock ribbon carries no supply rail. Brick power at J1 is otherwise always on. |
| J10 | PCM5102 harness (DNP) | 5 V, GND, BCLK, LRCLK, DIN, line L, line R, audio GND. |
| J11 | Display-driver audio (DNP) | Line L, line R, analog GND. |
| JP3 / JP4 | Audio source selectors (DNP) | 1–2 display audio, 2–3 PCM5102. |
| J-AMP | PAM8403 inputs (DNP) | L, R, GND, GND. |
| J-SPK | Speaker return (DNP) | OUT+ to IDC 39 and OUT− to IDC 40. Both lines are separate from ground. |

### Input protection

The J1 supply feeds F1, then D1 and the buck converter. The old combined
LCD and carrier load estimate included the retired J2 display supply.
F1 (Bourns MF-RX300/72-0-14) remains provisional. Confirm the brick rating,
startup peak, sustained load and local fuse temperature before release.
Check connector and cable ratings and review the [fuse curves](https://www.bourns.com/docs/product-datasheets/mf-rx72.pdf)
against the measured carrier load.

### Socket and controls

| Function, in signal order | FPGA package pins | J3 physical pads |
|---|---|---|
| Left, right, fire, start 1P, reserved start 2P | 48, 49, 31, 32, 33 | 30, 29, 28, 27, 11 |
| Reserved volume A and B, NFC tap | 34, 35, 36 | 12, 14, 3 |
| SW1, DIP A bits 0–7 | 37, 38, 39, 40, 41, 42, 53, 54 | 2, 1, 4, 13, 15, 16, 18, 19 |
| SW2, DIP B bits 0–7 | 55, 56, 57, 51, 27, 28, 29, 30 | 20, 21, 22, 17, 7, 8, 9, 10 |
| Tang 5 V in, GND, 3.3 V out | — | 31, 26, 25 |

*(J3 pads 5, 6, 48 — FPGA pins 25, 26, 63 — were wired to J10 for the removed I²S path and are now unused/no-connect in FPGA builds.)*

The seven deck inputs and the NFC input each have a 330 Ω series resistor, 10 kΩ pull-up and an ESD-array channel. Place the ESD arrays near the incoming connectors with a short ground return. Both DIP banks close to ground through their own 330 Ω series paths and have 10 kΩ pull-ups. The carrier shares several Tang pins with the onboard microSD and LCD functions. Leave the microSD slot and LCD expansion connectors unused in this configuration. Verify header orientation on the physical module before routing the PCB.

## FPGA allocation

Of 24 planned carrier inputs, the current FPGA build enables Left, Right,
Fire, START 1P and the NFC tap. START 2P, the two volume lines and 16 DIP
lines are reserved. The spare coin input on FPGA pin 50 has no J3 mapping.
HDMI uses the onboard connector. See the [pin sheet](pin-sheet.md) and
[game settings](dip-switches.md) for active and planned functions.

## Open items before layout

- [ ] Complete the [remaining ribbon checks](pin-sheet.md#open-checks).
- [ ] Check the keyed 2×20, 2.54 mm shrouded J4 header against the actual plug.
- [ ] Mounting: hole pattern / standoffs to the cab's board shelf
- [ ] Confirm module fit and polarity, measure brick current and fuse temperature, prove the firmware pinout, and review the power and ESD layout before fabrication.
