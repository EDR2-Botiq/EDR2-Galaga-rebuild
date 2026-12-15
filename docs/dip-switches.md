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
| `dip_b_n[0..7]` — 55, 56, 57, 51, 27, 28, 29, 30 | **DIPSW A** | Coinage, bonus life, lives |
| `dip_a_n[0..7]` — 37, 38, 39, 40, 41, 42, 53, 54 | **DIPSW B** | Difficulty, demo sounds, freeze, rack test, cabinet |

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
| 7 | 6 | 53 | unused | — | — |
| 8 | 7 | 54 | Cabinet type | cocktail mode | **upright** ← factory |

Keep switch 8 **on** (upright): the prototype has no P2 controls wired, and
cocktail mode flips the screen for a second player.

## Factory-default sticker summary

| Bank | Switches ON | Meaning |
|---|---|---|
| **A** (RTL `dip_b_n`) | 1, 2, 3, 5, 8 | 1 coin 1 play · bonus 20K/70K/70K · 3 fighters |
| **B** (RTL `dip_a_n`) | 3, 5, 6, 7, 8 | Medium · demo sound on · normal · upright |

These two ON-patterns produce the `dip_b = 8'h97` / `dip_a = 8'hF4`
factory values. Note: while the physical DIP banks are disabled in the
prototype RTL (2026-12-15), `galaga_tn9k_top.sv` hardwires **FREE PLAY**
(`dip_b = 8'h90`, switches 1–3 off; `dip_a = 8'hF4`) and `galaga_io_06xx.sv`
pins the 51xx credit byte at `0xA0`.

## How to set Free Play (and switch back to Coin / NFC mode)

### 1. Current prototype (physical DIP banks disabled — RTL edit)

Edit `dip_b_l` in `fpga/tn9k/boards/tn9k/galaga_tn9k_top.sv` (line 182):

- **Free Play (current default)**:
  ```systemverilog
  wire [7:0] dip_b_l = 8'h90;   // bits [2:0] = 3'b000 (DIPSW A sw 1-3 OFF)
  ```
- **1 Coin / 1 Play (coin / NFC credit mode)**:
  ```systemverilog
  wire [7:0] dip_b_l = 8'h97;   // bits [2:0] = 3'b111 (DIPSW A sw 1-3 ON)
  ```

To pick another coinage ratio from the **DIPSW A Switches 1–3** table above,
set the low 3 bits `dip_b_l[2:0]` (`1` = switch ON, `0` = switch OFF) while
keeping `dip_b_l[7:3]` at `8'h90` (bonus 20K/70K, 3 fighters). After editing,
rebuild and flash the Tang Nano 9K following [`docs/programming.md`](programming.md).

### 2. Carrier board with physical DIP switches (when re-enabled)

1. On **SW2** (original **DIPSW A**, RTL `dip_b_n`, FPGA pins `55, 56, 57, 51, 27, 28, 29, 30`):
   - Set switches **1, 2, 3 = OFF** for **Free Play** (or **ON, ON, ON** for **1 Coin / 1 Play**).
   - Leave switches 4–8 at factory defaults (5 ON, 8 ON).
2. Press onboard **S1** (soft reset) or power-cycle the board so the FPGA
   re-latches the switches — DIP changes never take effect mid-game.

### 3. How Free Play works in RTL

- `fpga/tn9k/rtl/galaga_core.sv` asserts `dip_free_play = (dip_b[2:0] == 3'd0)`.
- `fpga/tn9k/rtl/galaga_io_06xx.sv` also tracks `free_play` when the Galaga
  main CPU configures the 51xx with `0` coins/credit, and whenever
  `free_play || dip_free_play` is true it pins `credits` at `100` so every
  credit-mode read returns BCD `0xA0` (matching the original arcade 51xx).

### 4. How to verify

- On the attract screen, the bottom/HUD banner shows **`FREE PLAY`** instead of
  `CREDIT 0` / `INSERT COIN`.
- Pressing **START 1P** starts a game directly without inserting a coin or
  pressing onboard **S2**.

## For the NFC deployment

When NFC taps should gate credits per play, set coinage to **1 coin → 1 play**
(`8'h97` / SW2 switches 1–3 **ON**) so each tap adds `NFC_COINS_PER_TAP` credits.
With **free play** (`8'h90` / SW2 switches 1–3 **OFF**) active instead, players
can press START freely without coins.
