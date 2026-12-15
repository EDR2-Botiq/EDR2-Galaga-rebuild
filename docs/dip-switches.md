# Game settings and DIP reference

The current board build uses constants in
[galaga_tn9k_top.sv](../fpga/tn9k/boards/tn9k/galaga_tn9k_top.sv).
The physical banks are reserved. Resetting with S1 does not change the settings.

## Coinage and free play

| Mode | `dip_b_l` | Effect |
|---|---|---|
| Default | `8'h97` | One coin per play. Each NFC tap requests one coin by default. |
| Free play | `8'h90` | START 1P works without a coin. The title screen shows FREE PLAY. |

Edit `dip_b_l` and [rebuild and flash](programming.md). For other coin
ratios, change bits 0–2 only. The default high bits select three fighters
and bonus fighters at 20K, 70K and every 70K thereafter.

## Bank names

The CPU reads one bit from each bank at each address from `0x6800` to
`0x6807` in [galaga_cpu_board.sv](../fpga/tn9k/rtl/galaga_cpu_board.sv).
Switch 1 corresponds to bit 0. In these tables ON means 1. The [original
board labels](references.md) and the RTL bank names are reversed.

| Original bank | RTL constant | CPU data bit | Reserved package pins in bit order |
|---|---|---|---|
| A, coinage and lives | `dip_b_l = 8'h97` | 0 | 55, 56, 57, 51, 27, 28, 29, 30 |
| B, difficulty and sound | `dip_a_l = 8'hF4` | 1 | 37, 38, 39, 40, 41, 42, 53, 54 |

## DIPSW A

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

## DIPSW B

| Switch | Bit | Pin | Setting | off | on |
|---|---|---|---|---|---|
| 1 + 2 | 0–1 | 37, 38 | Difficulty | off+off = **Medium** ← factory | on+off = Hard, off+on = Hardest, on+on = Easy |
| 3 | 2 | 39 | unused | — | — |
| 4 | 3 | 40 | Demo (attract) sound | **sound on** ← factory | sound off |
| 5 | 4 | 41 | Freeze (test: freezes gameplay) | screen freezes | **normal** ← factory |
| 6 | 5 | 42 | Rack test (service screens) | rack test screens | **normal** ← factory |
| 7 | 6 | 53 | unused | — | — |
| 8 | 7 | 54 | Cabinet type | cocktail mode | **upright** ← factory |

Keep switch 8 **on** (upright): the prototype has no P2 controls wired, and
cocktail mode flips the screen for a second player.

## Factory-default sticker summary

| Bank | Switches ON | Meaning |
|---|---|---|
| **A** (`dip_b_l`) | 1, 2, 3, 5, 8 | 1 coin 1 play · bonus 20K/70K/70K · 3 fighters |
| **B** (`dip_a_l`) | 3, 5, 6, 7, 8 | Medium · demo sound on · normal · upright |

## Free play credit reporting

- `fpga/tn9k/rtl/galaga_core.sv` asserts `dip_free_play = (dip_b[2:0] == 3'd0)`.
- `fpga/tn9k/rtl/galaga_io_06xx.sv` also enables free play when the main CPU
  configures the 51xx with `0` coins per credit. In free play the credit byte
  normally reads `0xA0` (100). An accepted start reports `0x99` for 1P or
  `0x98` for 2P for one read so the ROM sees the credit decrease. The next
  read returns `0xA0`.
