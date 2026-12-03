# Arcade1Up Galaga: control board pinout

Measured by continuity testing on the control board that connects the control deck to the main board. Last updated 3 December 2026.

## Board

- Silkscreen: "Galaga / Pac-Man / Space Invader" (one board shared by three cabinets)
- 40-pin IDC header: **CON1** (2 rows of 20)
- Galaga has a 2-way joystick (left/right) plus fire, so the Up/Down connector is not used
- IDC pin numbers below are as read during testing. Confirm pin 1 against the red stripe on the ribbon cable before relying on them.

## Board connectors (top side, left to right)

| # | Silkscreen | Pins |
|---|---|---|
| 1 | Start P1 | 2 |
| 2 | Start P2 | 2 |
| 3 | P1-A (fire) | 2 |
| 4 | Down / UP / P1 | 4 (unused on Galaga) |
| 5 | Right / Left / P1 | 4 |
| 6 | SPK | 2 |
| 7 | Power | 2 |
| 8 | VOL | 3 |

## Signals

| IDC pin | Connector | Connector pin | Function | Status |
|---|---|---|---|---|
| 11 | 2 (Start P2) | 1 | Start P2 | Confirmed |
| 12 | 1 (Start P1) | 1 | Start P1 | Confirmed |
| 21 | 5 (Right/Left) | 3 | Left or Right | Direction unconfirmed |
| 22 | 5 (Right/Left) | 1 | Right or Left | Direction unconfirmed |
| 23 | 3 (P1-A) | 1 | Fire | Confirmed |
| 35 | 7 (Power) | 1 | Power switch, side A | Confirmed |
| 36 | 7 (Power) | 2 | Power switch, side B | Confirmed |
| 37 | 8 (VOL) | 1 | Volume signal | Up/down unconfirmed |
| 38 | 8 (VOL) | 2 | Volume signal | Up/down unconfirmed |
| 39 | 6 (SPK) | 2 | Speaker | Confirmed |
| 40 | 6 (SPK) | 1 | Speaker | Confirmed |

## Ground

Shared ground net: IDC **14, 18, 29, 30, 31, 32**.

| Connector | Ground pins |
|---|---|
| 1 (Start P1) | 2 |
| 2 (Start P2) | 2 |
| 3 (P1-A) | 2 |
| 4 (Down/UP) | 2 and 4 |
| 5 (Right/Left) | 2 and 4 |
| 8 (VOL) | 3 |

IDC 14 and 18 are confirmed. IDC 29 to 32 are probable and need a check that each beeps to pin 14 and nothing else.

## Unused or untested

- IDC 19 and 20: connector 4 (Down/UP), not used on Galaga
- IDC 1 to 10, 13, 15 to 17, 24 to 28, 33, 34: not traced, probably unused

## Open items

1. Work out which of IDC 21 and 22 is Left and which is Right.
2. Confirm IDC 29 to 32 are true grounds.
3. Work out which of IDC 37 and 38 is volume up and which is down.
4. Confirm pin 1 position on CON1.

## How these were measured

1. Power off, everything unplugged.
2. Multimeter in continuity mode.
3. One probe on a connector pin, the other on each IDC pin until it beeped.
4. Results logged as "IDC pin = connector, pin".
5. Speaker and power connectors read as shorted until their coil and switch were taken into account.
