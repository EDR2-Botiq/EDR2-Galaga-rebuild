# Controls pinout — Arcade1Up Galaga Gen1 deck ribbon (40-pin IDC)

**TRACED** — measured by continuity testing by **Swee Seng, 2026-12-03**.
Raw field log: [measurements](controls-pinout-trace-log.md). Method: continuity mode,
power off, probe connector pin -> IDC pin. Worksheet was
[trace worksheet](controls-trace-form.md).

## Board

- Control-deck PCB silkscreen: **"Galaga / Pac-Man / Space Invader"** — one
  shared board across three cabinet types (explains unused pins)
- 40-pin IDC header: **CON1** (2 rows of 20)
- Galaga deck: 2-way joystick + FIRE + 2x START + 3-position VOL + OFF/ON + speaker

## Traced signals

| IDC pin | Connector | Conn pin | Function | Status |
|---|---|---|---|---|
| 11 | Start P2 | 1 | START 2P | Confirmed |
| 12 | Start P1 | 1 | START 1P | Confirmed |
| 21 | Right/Left | 3 | Left | Confirmed |
| 22 | Right/Left | 1 | Right | Confirmed |
| 23 | P1-A | 1 | FIRE | Confirmed |
| 35 | Power | 1 | Power switch side A | Confirmed |
| 36 | Power | 2 | Power switch side B | Confirmed |
| 37 | VOL | 1 | Volume signal | up/down unconfirmed |
| 38 | VOL | 2 | Volume signal | up/down unconfirmed |
| 39 | SPK | 2 | Speaker + | Confirmed |
| 40 | SPK | 1 | Speaker - | Confirmed |

## Ground

Shared ground net: IDC **14, 18** confirmed; **29, 30, 31, 32** probable
(each still needs a beep-to-14 check).

Connector ground pins: Start P1 pin 2, Start P2 pin 2, FIRE pin 2,
Down/UP pins 2+4, Right/Left pins 2+4, VOL pin 3.

## Unused / not on the ribbon

- IDC 19, 20: Down/UP connector switches — **not used on Galaga** (2-way)
- IDC 1-10, 13, 15-17, 24-28, 33, 34: not traced, probably unused (shared
  board: Pac-Man 4-way stick and Space Invaders use some of these)
- **No +12 V / +5 V on the ribbon** — the deck is passive switches only.
  Power rails seen on decks (LED-button kits) must arrive by a separate
  path. Consequence for the rebuild: **carrier takes 12 V straight from the
  brick** (as designed) and makes its own 5 V.

## Physical condition (deck)

- 2026-12-07, after the first few games (Victor, Billy, Terence): the
  direction stick feels a bit sticky. Electrical directions verified correct,
  so the cause is mechanical — shaft/bushing friction, gummy factory grease,
  or the microswitches. Follow-up: clean the shaft, re-lube with silicone
  spray (not WD-40 on plastic), inspect the dust cover and microswitch
  actuators; if it stays sticky, budget a replacement 2-way stick.

## Bench follow-up

Victor, Billy and Terence confirmed Left, Right, Fire and START 1P in
game on 2026-12-07. The middle volume position leaves both lines open.
The [bench checklist](pin-sheet.md#open-checks) tracks the remaining
measurements. Use the [pin sheet](pin-sheet.md) for FPGA connections.
