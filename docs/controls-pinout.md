# Controls pinout — Arcade1Up Galaga Gen1 deck ribbon (40-pin IDC)

**Field worksheet for the trace session:** `docs/controls-trace-form.md`
(printable, with connector diagram `docs/img/idc40-pinout.svg`). Results get
transcribed here after sign-off.

Method: **guess then verify.** Guess table below from community teardowns;
verify each line with a multimeter (continuity mode) and fill in the Status
and Ribbon-pin columns. Nothing gets trusted until it beeps.

## Signal guess table

| # | Signal | Wires (guess) | How to verify | Ribbon pins | Status |
|---|--------|----------------|---------------|-------------|--------|
| 1 | Joystick UP | pair: switch + common | tilt stick up, beep | | |
| 2 | Joystick DOWN | pair | tilt down | | |
| 3 | Joystick LEFT | pair | tilt left | | |
| 4 | Joystick RIGHT | pair | tilt right | | |
| 5 | FIRE A (deck button) | 2-pin plug | press button | | |
| 6 | FIRE B (deck button) | 2-pin plug | press button | | |
| 7 | START | 2-pin plug, on deck or front panel | press | | |
| 8 | Speaker + | pair to speaker (yellow wires per volume mod) | low-ohms to speaker cone tag / measure ~4-8 ohm | | |
| 9 | Speaker - | pair | | | |
| 10 | +12 V rail | 1+ pins, shared with LED-button kits | volts mode vs GND | | |
| 11 | +5 V rail | 1+ pins | volts mode vs GND | | |
| 12 | GND (common return) | likely 2-4 pins, all beeping together | beep between GND pins | | |
| 13 | Volume +/- (if fitted) | 2 x 2-pin | look for extra deck buttons | | |
| 14 | Power switch? | 2 wires | rocker at rear — trace whether it joins this ribbon or is separate | | |

Expected usage: ~19-22 of 40 pins. Unused pins: note but don't assume spare.

## Verification procedure

1. Unplug ribbon from main board (dead board = safe, no power).
2. Work deck-side: identify each white plug, photograph it with wire colors.
3. Joystick: each 4-pin plug = 2 direction pairs. Find the shared pin of each
   pair, then actuate the stick to confirm which pair is which direction.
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
