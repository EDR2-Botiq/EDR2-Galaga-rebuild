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

Assembly is ours (through-hole + socketed modules only), so no JLCPCB
SMT service needed — order bare PCBs.

## Proposed board description (v1.0 concept)

A single 2-layer, through-hole-friendly PCB (~100 x 80 mm, 4 mounting holes)
that mounts on the cabinet's board shelf and presents every connection the
dead main board used to provide:

```
                 12 V brick (existing)
                        |
                [J1] 12 V IN (2.1 mm barrel or screw terminal)
                        |
                   fuse + reverse protection
                   /                    \
        [J2] 12 V OUT             [U1] LM2596-5.0 buck
        to HDMI-LVDS              12 V -> 5.0 V (2 A)
        driver board                  |
                                   5 V rail
                                   |          \
                 Schottky SS34     |           +---------------+
                 -> 9K 5 V pin     |           | U4 PAM8403    |
                                   |           | amp module    |
                         +---------+-------+   | with built-in |
                         | U2 Tang Nano 9K |   | volume pot    |
                         | module (2x24    |   +-------+-------+
                         | pads = J3)      |           |  speaker out
                         +---+---------+---+           |
                I2S BCLK/LRCLK/DATA |         +-------+-------+
                                    +-------->| U3 PCM5102    |
                                              | I2S DAC       |
                                              +---------------+

        [J4] 2x20 shrouded box header (keyed) —— original deck ribbon
             |- control switch lines -> 330R + ESD -> 9K GPIO (pull-ups)
             |- speaker pair          <- PAM8403 output
             |- 12 V / 5 V / GND      <- carrier rails
             `- unused conductors     -> test pads (v0.9 breakout)
```

### Connectors and controls

| Ref | Item | Purpose |
|-----|------|---------|
| J1 | 12 V DC in | From the original Arcade1Up brick (fuse + reverse protection) |
| J2 | 12 V out (pigtail/2-pin) | Feeds the HDMI->LVDS driver board |
| J3 | 2x24-pin 2.54 mm pads | Tang Nano 9K module socket (removable, USB-C programming) |
| J4 | 2x20 shrouded box header, keyed | Mates the cabinet's original deck ribbon |
| U3 | PCM5102 I2S DAC module | 9K I2S -> line-level audio |
| U4 | PAM8403 amp module w/ integrated volume pot | Line audio -> 8 ohm speaker; knob reachable via rear extension shaft or internal access hole |
| SW1 | (optional) service switch | Spare input wired like a deck button |
| LED1 | Power LED | 5 V rail indication |

### Electrical summary

- Input: 11-13 V DC (stock 12 V brick; label rating to be verified)
- 5 V rail: LM2596-5.0, derated ~2 A (loads: 9K ~0.3-0.5 A, amp peaks ~1 A)
- Control inputs: 3.3 V logic, internal + external 10 k pull-ups, 330 R
  series + ESD array per line; switches close to GND
- Audio: mono, PCM5102 line out -> PAM8403 module's integrated volume pot ->
  8 ohm speaker (via IDC)
- No mains anywhere on the board; total draw budget ~2.2 A peak at 12 V

### Assembly philosophy

Hand-solderable through-hole parts and socketed modules only (LM2596 module,
PCM5102 module, PAM8403 module, 9K board) — any contributor can rebuild or
repair it without SMD equipment. v0.9 of the same layout doubles as the
multimeter tracing tool (breakout pads on every IDC pin).

Status: **proposed** — layout starts after the trace session fills
`docs/controls-pinout.md` and the 9K bit-map pin assignment is done.

## On the carrier

1. **Tang Nano 9K footprint** — 2x24-pin 2.54 mm header pads (two headers);
   board is removable and programmed through its own USB-C. Physical
   clearance needed for the 9K's onboard HDMI + USB-C connectors (edge
   overhang or cutout).
2. **40-pin IDC routing** — shrouded box header (2x20, 2.54 mm) mating the
   cabinet's original deck ribbon plug; GPIO router per the traced pin map
   (`docs/controls-pinout.md`, pending).
3. **Power** (original 12 V brick stays, so bucking happens on the carrier)
   - In: cabinet 12 V brick -> 2 A polyfuse + reverse-protection MOSFET/diode
   - 12 V pass-through -> HDMI->LVDS driver board (~1.0-1.5 A with backlight)
   - **5 V buck**: LM2596-5.0 modules (decided). Notes: true 3 A only with
     good airflow/heatsink — derate to ~2 A continuous (our rail draws
     ~0.5-1 A, fine). Adjust trimpot to 5.0-5.1 V under load before first
     9K power-up, and verify output ripple on the bench.
   - 9K injection: buck -> Schottky (SS34) -> 9K 5 V header pin, so the 9K's
     own USB-C stays usable for programming with no supply fighting (verify
     9K schematic: if VBUS already diode-ORed, the extra Schottky is belt and
     braces; keep it either way)
   - Budget check: brick label must be verified (12 V/2 A typical A1Up) —
     driver ~1.3 A + 5 V rail ~1 A reflected to 12 V side ~= 2.2 A peak.
     If the stock brick is only 2 A, either downsize expectations or swap to
     a quality 12 V 3-4 A brick (record decision).
4. **Audio** (revised 2026-12-07 — dual path, populated per bench result)
   - **Path 1 (primary):** 9K HDMI audio -> **LCD driver board** (the
     HDMI/VGA scaler extracts the 48 kHz PCM the TN9K core embeds in the
     HDMI stream) -> analog audio out -> **J-AMP terminal** -> **PAM8403
     amp module with built-in volume pot (off the carrier)** -> speaker
     (stock mono, ~8 ohm)
   - **Path 2 (fallback, DNP option):** 9K I2S (BCLK/LRCLK/DATA, pins
     19/20/21, pins stay driven by the RTL) -> **PCM5102 module** ->
     **SB1 solder jumper** -> same PAM8403. If the bench test confirms the
     driver board extracts audio, the PCM5102 module is **not populated**
     (DNP); the carrier still carries the header so it can be fitted later
   - **PAM8403 amp and speaker are OFF the carrier** (mounted in the cab).
     The carrier provides two terminals only: **J-AMP** (audio + GND to the
     amp) and **J-SPK** (speaker return wired to IDC 39/40 nets, so the
     stock deck speaker harness stays untouched)
   - Selection: **SB1 solder jumper pads** in series with the PCM path —
     trace bridged = PCM path active; **cut = HDMI-audio only** (ship
     bridged only if the PCM5102 is fitted; the driver-board audio path is
     hard-wired and always live)
   - Bench decision point (`docs/display.md`): does the driver board expose
     an audio output? HDMI audio works -> fit nothing extra and **cut SB1**;
     not -> fit the PCM5102 module and keep SB1 bridged
   - Volume = the amp module's own integrated pot: no separate pot needed on
     the carrier. Mount the module so the knob is reachable (rear-panel
     extension shaft or an internal access hole) for venue set-and-forget.
5. **Protection (public-use machine)** — 220-470 R series + ESD/TVS arrays on
   every control input from the IDC; reverse-polarity/fuse on 12 V in.
6. **Extras** — power LED, spare IDC pins broken out for marquee LEDs /
   future service buttons, **J5: NFC reader header** (3.3 V, GND, SPI/UART,
   IRQ) reserved for the proposed NFC coin insert (`docs/nfc-coin.md`)

## Why this beats rewiring

- Cabinet harness, deck, joystick, buttons, speakers all stay stock
- The core becomes a plug-in module: swap/upgrade the 9K without touching the cab
- v0.9 of this same carrier doubles as the tracing tool: 40-pin IDC + breakout
  pads, multimeter-map the ribbon before final v1.0 layout

## 9K pin budget (verified against Sipeed wiki)

Board facts: 2x24P 2.54 mm headers, ~35 usable GPIO; onboard HDMI connector
on dedicated pins; 2 user buttons + 6 LEDs onboard; 27 MHz osc + 2 PLLs;
BL702 gives USB-JTAG **and** USB-UART.

| Function | 9K pins |
|---|---|
| HDMI video | 0 (onboard connector) — audio rides the same HDMI stream to the driver board |
| Controls in (L/R, FIRE, START 1P, START 2P, coin) | 5 |
| VOL 3-position switch lines A/B | 2 |
| NFC coin tap pulse (J5; full PN532 interface would add ~3 more) | 1 |
| I2S (spare — audio now via driver board; kept as fallback/debug breakout) | 3 |
| DIP switch banks 2x8 | 16 |
| Debug UART (BL702) | 2 |
| Status LED out | 1 |
| **Used** | **~30 of ~35** (27 in the RTL today + UART + LED) |

Prototype allocation is in `fpga/tn9k/boards/tn9k/galaga.cst` (new pins
adjacency-based, unverified until a Gowin build) and the settings each DIP
switch controls are in `docs/dip-switches.md`. If more lines are needed for
the full PN532 interface, the DIP banks can move to a 74HC165 shift register
(3 pins for all 16 switches).

Constraints: avoid JTAG/MODE0/1/DONE pins; exclude header pins multiplexed
with the RGB LCD FPC (we don't use the FPC); every control input gets
internal pull-up + external 10k on carrier; series 330R + ESD array per line.
Final pin assignment from the official 9K bit-map before layout.

## Open items before layout

- [x] Ribbon connector identified from photo: **40-pin (2x20) 2.54 mm keyed
      IDC socket** -> carrier needs a 2x20 shrouded box header (keyed)
- [x] 9K pin budget check — done; RTL now allocates 27 of ~35 GPIO (see table
      above)
- [x] Trace session (Swee Seng, 2026-12-03): 18 pins mapped —
      `docs/controls-pinout.md`. L/R direction confirmed in game
      (2026-12-07); 3 small open items remain (pin-1 orientation,
      VOL LOW/HIGH line ID, grounds 29-32)
- [x] Ribbon carries **no power rails** — carrier takes 12 V straight from
      the brick (as designed)
- [ ] Speaker impedance/rating
- [ ] Mounting: hole pattern / standoffs to the cab's board shelf
- [ ] Create EasyEDA **Pro** project (`docs/easyeda-mcp.md`): schematic from
      this doc's block diagram, LCSC
      part selection (LM2596 module or discrete, PCM5102, PAM8403 w/ pot,
      2x20 box header, SS34, ESD arrays), board outline per mounting holes

Rules: no mains on this board (external 12 V brick); every 9K input
series-resistor'd; stock harness untouched.
