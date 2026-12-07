# DIP switch settings — 2 × 8 banks

What each of the 16 physical switches does in the TN9K core. Settings and
values match the original Galaga board, sourced from the MAME
`src/mame/namco/galaga.cpp` driver (`INPUT_PORTS_START(galaga)`, DSWA/DSWB
blocks with `PORT_DIPLOCATION`). The game reads both banks through the 06xx
mux at addresses 0xD000–0xD007: address *n* returns bit *n* of bank A
(data bit 0) and bit *n* of bank B (data bit 1).

## Naming warning: RTL port vs original bank

The RTL port names are **swapped** relative to the original board silk
(matching the FPGA core the port names came from):

| RTL port / pins | Original board bank | Contains |
|---|---|---|
| `dip_b_n[0..7]` — 45, 46, 47, 51, 27, 28, 29, 30 | **DIPSW A** | Coinage, bonus life, lives |
| `dip_a_n[0..7]` — 37, 38, 39, 40, 41, 42, 43, 44 | **DIPSW B** | Difficulty, demo sounds, freeze, rack test, cabinet |

Switch 1 of a bank = bit 0, switch 8 = bit 7. Physical convention for the
prototype: switch **ON** closes to GND and reads as bit = 1. Values are
latched at power-on / soft reset (S1).

## DIPSW A (RTL `dip_b_n`) — Coinage, bonus life, lives

### Switches 1–3: Coinage

| Sw 1 | Sw 2 | Sw 3 | Coins per play |
|---|---|---|---|
| off | off | off | **Free play** |
| on | off | off | 2 coins → 3 plays |
| off | on | off | 3 coins → 1 play |
| on | on | off | 1 coin → 2 plays |
| off | off | on | 4 coins → 1 play |
| on | off | on | 1 coin → 3 plays |
| off | on | on | 2 coins → 1 play |
| on | on | on | 1 coin → 1 play ← factory |

### Switches 4–6: Bonus fighter (standard, when the game starts with ≤ 4 fighters)

| Sw 4 | Sw 5 | Sw 6 | Bonus fighter |
|---|---|---|---|
| off | off | off | none |
| on | off | off | 30K, then every 100K |
| off | on | off | 20K, 70K, then every 70K ← factory |
| on | on | off | 20K and 60K only |
| off | off | on | 20K, 60K, then every 60K |
| on | off | on | 30K, 120K, then every 120K |
| off | on | on | 20K, 80K, then every 80K |
| on | on | on | 30K and 80K only |

(If switches 7–8 give a 5-fighter start, the game uses a different bonus
table: 30K-based values — only matters if you set 5 lives.)

### Switches 7–8: Starting fighters

| Sw 7 | Sw 8 | Fighters |
|---|---|---|
| off | off | 2 |
| on | off | 4 |
| off | on | 3 ← factory |
| on | on | 5 |

## DIPSW B (RTL `dip_a_n`) — Difficulty, sound, test modes, cabinet

| Switch | Bit | Pin | Setting | off | on |
|---|---|---|---|---|---|
| 1 + 2 | 0–1 | 37, 38 | Difficulty | off+off = **Medium** ← factory | on+off = Hard, off+on = Hardest, on+on = Easy |
| 3 | 2 | 39 | unused | — | — |
| 4 | 3 | 40 | Demo (attract) sound | **sound on** ← factory | sound off |
| 5 | 4 | 41 | Freeze (test: freezes gameplay) | screen freezes | **normal** ← factory |
| 6 | 5 | 42 | Rack test (service screens) | rack test screens | **normal** ← factory |
| 7 | 6 | 43 | unused | — | — |
| 8 | 7 | 44 | Cabinet type | cocktail mode | **upright** ← factory |

Keep switch 8 **on** (upright): the prototype has no P2 controls wired, and
cocktail mode flips the screen for a second player.

## Factory-default sticker summary

| Bank | Switches ON | Meaning |
|---|---|---|
| **A** (RTL `dip_b_n`) | 1, 2, 3, 5, 8 | 1 coin 1 play · bonus 20K/70K/70K · 3 fighters |
| **B** (RTL `dip_a_n`) | 3, 5, 6, 7, 8 | Medium · demo sound on · normal · upright |

These two ON-patterns produce exactly the `dip_b = 8'h97` / `dip_a = 8'hF4`
values the core shipped with.

## For the NFC deployment

Set DIPSW A switches 1–3 to **off/off/off = free play** if credits should be
managed purely by the NFC/tap system, and leave the rest at factory
defaults. With coinage active instead, each NFC tap adds
`NFC_COINS_PER_TAP` real coins toward the next credit.
