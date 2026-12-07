# Controls pinout — Arcade1Up Galaga Gen1 deck ribbon (40-pin IDC)

**TRACED** — measured by continuity testing by **Swee Seng, 2026-12-03**.
Raw field log: `docs/controls-pinout-trace-log.md`. Method: continuity mode,
power off, probe connector pin -> IDC pin. Worksheet was
`docs/controls-trace-form.md`.

## Board

- Control-deck PCB silkscreen: **"Galaga / Pac-Man / Space Invader"** — one
  shared board across three cabinet types (explains unused pins)
- 40-pin IDC header: **CON1** (2 rows of 20)
- Galaga deck: 2-way joystick + FIRE + 2x START + VOL +/- + OFF/ON + speaker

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

## Open items (close these on the bench)

1. **Pin-1 orientation of CON1** — critical: if flipped, all numbers mirror.
   Confirm against the ribbon's red stripe / connector triangle mark.
2. ~~Left vs Right: tilt the stick left/right while beeping IDC 21/22 to
   connector 5 pin 1/3.~~ Done — verified in game on the actual machine
   2026-12-07 by Victor, Billy and Terence: IDC 21 = Left, IDC 22 = Right,
   matching `joy_n[0]`/`joy_n[1]`. Same session confirmed FIRE and
   START 1P in game.
2. VOL positions: with the switch on MED both IDC 37 and 38 should be open
   (confirmed). Check LOW and HIGH: exactly one of IDC 37/38 should ground in
   each position — record which, to resolve the A/B = LOW/HIGH assignment.
4. Grounds: beep IDC 29-32 to IDC 14.

## 9K mapping (draft)

- Switch lines (11, 12, 21, 22, 23) -> 9K GPIO, 3.3 V, internal + external
  10 k pull-up, switch closes to GND (14/18/29-32) -> GND.
- LEFT/RIGHT + FIRE + START1 are all Galaga needs; START2 and VOL +/- are
  spares (carrier uses the amp's own analog pot for volume).
- Speaker pair (39/40) -> carrier PAM8403 output.
- Power switch (35/36) -> in series with the carrier's 12 V input, so the
  deck's OFF/ON rocker stays the machine's power switch.
- Galaga game needs: LEFT/RIGHT + FIRE + START 1P. Everything else is bonus.
