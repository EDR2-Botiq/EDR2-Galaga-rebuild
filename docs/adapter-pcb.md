# Carrier board ("deck-to-9K" baseboard)

Goal: one neat, mountable board that replaces the dead main board mechanically
and electrically. The Tang Nano 9K plugs onto it; the cabinet's original
40-pin IDC deck plug, power, and speakers plug into it. No cutting, fully
reversible, stock-looking install for public display.

**Toolchain: EasyEDA Pro** (desktop client v4.1.70+, with its built-in
CLI/MCP server so AI agents can drive schematic/PCB/DRC/Gerber work — setup
and rules: `docs/easyeda-mcp.md`; installed on Terence's machine 2026-12-07,
v4.1.126). Design files will live in `hardware/` as EasyEDA project exports
(JSON) plus PDF/Gerber snapshots for people without the tool. EasyEDA's
LCSC integration lets us pick in-stock parts for the BOM directly.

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

> **Update (display & audio change):** The AUO M170ETN01.1 LVDS driver board and audio extraction are not working, and the project now uses a **standalone HDMI LCD monitor** with **HDMI audio only** (I2S is removed from the FPGA build). The existing EasyEDA v1 schematic under `hardware/Galaga Rebuild/sch/Carrier` still contains `J2` (12 V LCD driver), `J10` (PCM5102 I²S DAC), `J11` (driver-board line audio), and `JP3`/`JP4`; leave those **DNP / unused** on v1 builds or remove them in the next carrier revision.

The five EasyEDA Pro sheets under `hardware/Galaga Rebuild/sch/Carrier` implement the following connector schedule (including the now-unused `J2`, `J10`, `J11`, `JP3`/`JP4` audio/LVDS blocks). Pin lists read from pad 1 upwards. The Tang, LM2596 buck, optional PCM5102 DAC (DNP) and PAM8403 amplifier are removable modules. The carrier itself uses through-hole connectors, DIP switches and F1, plus surface-mount SS34 diodes, 0805 resistors and SOT-23-6 ESD arrays. Allow for mixed assembly when ordering.

| Ref | Connection | Pad order or function |
|---|---|---|
| J1 | Cabinet brick via barrel-to-terminal pigtail | 1 = positive 11–13 V, 2 = return. Verify the barrel polarity with a meter. |
| J2 | LCD driver supply | 1 = protected 12 V, 2 = GND. Downstream of F1 and D1. |
| J6 / J7 | Off-board LM2596 buck | J6 = IN+, IN−. J7 = OUT+, OUT−. Wire both pairs to the module and set 5.0 V under load before fitting the Tang or amp. |
| JP2 | Tang supply shunt | Fit for cabinet power. Remove before attaching powered USB-C. D2 blocks reverse current into the buck. For USB-only programming disconnect the optional J10 DAC harness to avoid driving an unpowered module. |
| J3 | Removable Tang Nano 9K | Physical pads below. The Tang provides the 3.3 V pull-up and reader supply. |
| J4 | Keyed 40-pin deck ribbon | IDC 14 and 18 are GND. Unassigned contacts, including IDC 29–32, are left open. |
| J5 | NFC pulse interface | 1 = 3.3 V, 2 = GND, 3 = active-low open-drain pulse from the external reader controller. A bare PN532 needs a controller to decode a tap. Verify available 3.3 V current for the chosen reader. |
| J8 | Off-board PAM8403 power | 1 = regulated 5 V, 2 = GND. |
| J9 | Deck rocker dry contacts | Pins 1/2 reach IDC 35/36 for an external low-current enable circuit. The stock ribbon carries no supply rail. Brick power at J1 is otherwise always on. |
| J10 | Optional PCM5102 breakout harness | 1 = 5 V module input, 2 = GND, 3 = BCLK, 4 = LRCLK, 5 = DIN, 6 = line L, 7 = line R, 8 = audio GND. Use a 5 V-input breakout with an onboard regulator, 3.3 V digital inputs and three-wire I²S mode. Wire by signal name. |
| J11 | Display-driver audio input | 1 = line L, 2 = line R, 3 = analog GND. Verify line-level output on the driver board before connecting. |
| JP3 / JP4 | Left / right source selectors | Fit one shunt per header. Pins 1–2 select display audio. Pins 2–3 select the PCM5102. The other source is isolated. |
| J-AMP | PAM8403 line-level inputs | L, R, GND, GND. Use one output channel for the stock mono speaker. |
| J-SPK | Amplified speaker return | Pin 1 = channel OUT+ to IDC 39. Pin 2 = the same channel OUT− to IDC 40. Both speaker wires are separate from GND. |

### Input protection and fuse estimate

J1 positive feeds F1, then the D1 series Schottky. The protected 12 V rail feeds the LCD driver and buck in parallel. The 5 V output supplies J8 and J10 directly, and feeds the Tang through D2 and JP2. Check D1 temperature at maximum load and the voltage at the LCD driver at minimum brick voltage.

**F1 is provisionally Bourns MF-RX300/72-0-14.** At 12 V, a 1.3 A display load and a 1 A load at 5 V draw about 1.81 A from the brick assuming 85% buck efficiency and 0.5 V of input-path loss. At 11 V, a 1.5 A display and 1.5 A at 5 V draw approximately 2.39 A assuming 80% efficiency and the same loss. These are design estimates.

The 3 A PPTC holds 3.00 A at 23 °C, 2.43 A at 40 °C and 2.16 A at 50 °C. Its nominal trip current is 6 A at 23 °C. A current-limited 2 A brick can enter protection before F1 trips and cannot supply the upper load estimate. Confirm the brick rating, cable and connector ratings, measured steady current, startup peak and local fuse temperature before release. If the cabinet sustains the upper load near 50 °C, revisit protection and cooling together. [Bourns thermal derating and time-to-trip curves](https://www.bourns.com/docs/product-datasheets/mf-rx72.pdf)

### Socket and controls

| Function, in signal order | FPGA package pins | J3 physical pads |
|---|---|---|
| Left, right, fire, start 1P, start 2P | 48, 49, 31, 32, 33 | 30, 29, 28, 27, 11 |
| Volume A, volume B, NFC tap | 34, 35, 36 | 12, 14, 3 |
| SW1, DIP A bits 0–7 | 37, 38, 39, 40, 41, 42, 53, 54 | 2, 1, 4, 13, 15, 16, 18, 19 |
| SW2, DIP B bits 0–7 | 55, 56, 57, 51, 27, 28, 29, 30 | 20, 21, 22, 17, 7, 8, 9, 10 |
| Tang 5 V in, GND, 3.3 V out | — | 31, 26, 25 |

*(J3 pads 5, 6, 48 — FPGA pins 25, 26, 63 — were wired to J10 for the removed I²S path and are now unused/no-connect in FPGA builds.)*

The seven deck inputs and the NFC input each have a 330 Ω series resistor, 10 kΩ pull-up and an ESD-array channel. Place the ESD arrays near the incoming connectors with a short ground return. Both DIP banks close to ground through their own 330 Ω series paths and have 10 kΩ pull-ups. The carrier shares several Tang pins with the onboard microSD and LCD functions. Leave the microSD slot and LCD expansion connectors unused in this configuration. Verify header orientation on the physical module before routing the PCB.

## Why this beats rewiring

- Cabinet harness, deck, joystick, buttons, speakers all stay stock
- The core becomes a plug-in module: swap/upgrade the 9K without touching the cab

## 9K pin budget (verified against Sipeed wiki)

Board facts: 2x24P 2.54 mm headers, ~35 usable GPIO; onboard HDMI connector
on dedicated pins; 2 user buttons + 6 LEDs onboard; 27 MHz osc + 2 PLLs;
BL702 gives USB-JTAG **and** USB-UART.

| Function | 9K pins |
|---|---|
| HDMI video + audio | 0 (onboard connector) — `720×480p59.94` video and `48 kHz` stereo PCM audio go directly to the HDMI LCD monitor |
| Controls in (L/R, FIRE, START 1P, START 2P, coin) | 5 |
| VOL 3-position switch lines A/B | 2 |
| NFC coin tap pulse (J5; full PN532 interface would add ~3 more) | 1 |
| DIP switch banks 2x8 | 16 |
| Debug UART (BL702) | 2 |
| Status LED out | 1 |
| **Used** | **~27 of ~35** (24 planned GPIO + UART + LED) |

The active/planned carrier assignments are recorded in `fpga/tn9k/boards/tn9k/galaga.cst`. New assignments still require a Gowin place-and-route run and hardware bring-up. DIP behavior is documented in `docs/dip-switches.md`.

## Open items before layout

- [x] Ribbon connector identified from photo: **40-pin (2x20) 2.54 mm keyed
      IDC socket** -> carrier needs a 2x20 shrouded box header (keyed)
- [x] 9K pin budget check — done; planned allocation uses 24 of ~35 GPIO (see table
      above; I2S removed)
- [x] Trace session (Swee Seng, 2026-12-03): 18 pins mapped —
      `docs/controls-pinout.md`. L/R direction confirmed in game
      (2026-12-07); 3 small open items remain (pin-1 orientation,
      VOL LOW/HIGH line ID, grounds 29-32)
- [x] Ribbon carries **no power rails** — carrier takes 12 V straight from
      the brick (as designed)
- [ ] Speaker impedance/rating
- [ ] Mounting: hole pattern / standoffs to the cab's board shelf
- [x] Capture the carrier in EasyEDA Pro and check the exported schematic connectivity.
- [ ] Confirm module fit and polarity, measure brick current and fuse temperature, prove the firmware pinout, and review the power and ESD layout before fabrication.
