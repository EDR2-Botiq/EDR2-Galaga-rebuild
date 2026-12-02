# Controls pinout — Arcade1Up Galaga Gen1 deck ribbon (40-pin IDC)

**Field worksheet for the trace session:** `docs/controls-trace-form.md`
(printable, with connector diagram `docs/img/idc40-pinout.svg`). Results get
transcribed here after sign-off.

Method: **guess then verify.** Guess table below from community teardowns;
verify each line with a multimeter (continuity mode) and fill in the Status
and Ribbon-pin columns. Nothing gets trusted until it beeps.

## Signal guess table

> **Confirmed:** the joystick is **2-way — left/right only**. There are no
> UP/DOWN switches to trace. Galaga reads left/right anyway.

| # | Signal | Wires (guess) | How to verify | Ribbon pins | Status |
|---|--------|----------------|---------------|-------------|--------|
| 1 | Joystick LEFT | pair: switch + common | tilt stick left, beep | | |
| 2 | Joystick RIGHT | pair | tilt right | | |
| 3 | FIRE (deck button) | 2-pin plug | press button | | seen in panel photo |
| 4 | START 1P | 2-pin plug, yellow | press | | seen in panel photo ("start game" x2) |
| 5 | START 2P | 2-pin plug, yellow | press | | seen in panel photo |
| 6 | Speaker + | pair to speaker (yellow wires per volume mod) | low-ohms to speaker cone tag / measure ~4-8 ohm | | |
| 7 | Speaker - | pair | | | |
| 8 | +12 V rail | 1+ pins, shared with LED-button kits | volts mode vs GND | | |
| 9 | +5 V rail | 1+ pins | volts mode vs GND | | |
| 10 | GND (common return) | likely 2-4 pins, all beeping together | beep between GND pins | | |
| 11 | VOL+ | 2-pin | press | | CONFIRMED on deck (panel photo) |
| 12 | VOL- | 2-pin | press | | CONFIRMED on deck (panel photo) |
| 13 | Power switch OFF/ON | 2 wires | rocker on deck | | CONFIRMED on deck (panel photo); check if it rides this ribbon or the brick |

Expected usage: ~15-18 of 40 pins. Unused pins: note but don't assume spare.

## Verification procedure

1. Unplug ribbon from main board (dead board = safe, no power).
2. Work deck-side: identify each white plug, photograph it with wire colors.
3. Joystick: the plug carries the LEFT and RIGHT switch pairs. Find the
   shared pin of each pair, then tilt the stick to confirm which pair is
   which direction.
4. Buttons: beep each 2-pin plug, press to confirm.
5. Speaker: measure resistance across the pair (~4-8 ohm = speaker, not a
   switch).
6. Power rails: with ribbon unplugged there is no voltage — identify 12 V/5 V
   pins by tracing deck traces from the LED-kit/power splitter connector
   instead, or power up briefly with the old board if it still runs.
7. Map each deck signal to its ribbon conductor by beeping deck plug pin ->
   ribbon contact at the IDC end. Record conductor numbers here.
8. Cross-check: two independent mappings before trusting a pin (typo guard).

## 9K mapping (draft, after verification)

- Every switch line -> 9K GPIO, 3.3 V, internal pull-up enabled, switch closes
  to GND. Commons -> GND.
- Speaker pair -> carrier amp output (stock speaker is 8 ohm).
- +12 V -> carrier power in. +5 V -> spare/ignore (carrier makes its own).
- Galaga game needs: LEFT/RIGHT + FIRE + START. Everything else is bonus.
