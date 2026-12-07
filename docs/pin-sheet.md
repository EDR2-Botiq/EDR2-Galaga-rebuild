# Pin sheet — Tang Nano 9K Galaga prototype

**Bench reference. Source of truth: `fpga/tn9k/boards/tn9k/galaga.cst`.**
Detailed docs: `docs/controls-pin-map.md` (ribbon mapping),
`docs/dip-switches.md` (settings), `docs/controls-pinout.md` (deck side).

Status 2026-12-07: pins 31, 32, 48, 49 + onboard S1/S2/LEDs are **proven on
hardware**. All other external pins below are **new and unverified** — run a
Gowin build (it rejects bad pins) and check the Sipeed 9K bit-map before
wiring anything to them.

---

## 1. Rules before wiring

1. **Every external input is a passive switch to GND.** Never feed voltage
   into an FPGA pin. Inputs are active-low with internal pull-ups: pin reads
   0 = pressed / ON, 1 = released / OFF.
2. **Never connect anything to the 1.8 V bank** (onboard S1, S2, LEDs —
   pins 3, 4, 10, 11, 13, 14, 15, 16). Cabinet wiring uses 3.3 V pins only.
3. Ribbon ground = IDC **14, 18** (confirmed); **29, 30, 31, 32** probable —
   beep each to 14 before trusting.
4. If a new pin is rejected by the Gowin build, pick another free pin and
   update `galaga.cst` + this sheet together.

---

## 2. Cabinet ribbon hookup (40-pin IDC → FPGA)

Wire each deck switch between its FPGA pin and ribbon ground. Nothing else
goes to the FPGA — power and speaker stay on the carrier.

| IDC | Deck switch | → FPGA pin | Signal | Verify | Note |
|---:|---|---:|---|---|---|
| 21 | **Joystick LEFT** | 48 | `joy_n[0]` | in game | |
| 22 | **Joystick RIGHT** | 49 | `joy_n[1]` | in game | |
| 23 | **FIRE** | 31 | `joy_n[2]` | in game | |
| 12 | **START 1P** | 32 | `joy_n[3]` | in game | |
| 11 | **START 2P** | 33 | `btn_start2_n` | new | |
| 37 | **VOL line A** (3-pos switch) | 34 | `vol_a_n` | new | both 37+38 open = MED (confirmed) |
| 38 | **VOL line B** (3-pos switch) | 35 | `vol_b_n` | new | which line = LOW vs HIGH: bench test |
| 14, 18 | Ground | board GND | — | confirmed | |
| 29–32 | Ground | board GND | — | probable | beep to 14 first |
| 19, 20 | Up/Down connector | — | — | — | unused on Galaga (2-way stick) |
| 35, 36 | Power rocker | — | — | — | carrier 12 V input, not FPGA |
| 39, 40 | Speaker | — | — | — | carrier PAM8403, not FPGA |

No coin switch on the deck — coins come from the **NFC reader** (below) or
the onboard S2 button.

---

## 3. Non-ribbon connections

### NFC coin reader (PN532) → FPGA pin 36

| Reader wire | FPGA pin | Signal |
|---|---:|---|
| Tap/detect output (active-low pulse per tap) | 36 | `nfc_coin_n` |
| VCC | 3.3 V rail | — |
| GND | GND | — |

Each tap = `NFC_COINS_PER_TAP` coins (top-level parameter, default 1), added
as 50 ms coin pulses 100 ms apart. **Taps never auto-start** — the player
presses START 1P or 2P. (Full PN532 UART interface is reserved for later;
pins TBD, see `docs/nfc-coin.md`.)

### I2S audio pins (pins 19/20/21) — dual-path option, DNP per bench

Audio has **two paths** converging on the **off-board PAM8403 amp** (the
amp module and speaker mount in the cab, not on the carrier), selected by
**SB1 solder jumper pads** in series with the PCM path:

- **Path 1 (default):** HDMI stream → LCD driver board extracts the embedded
  48 kHz PCM → analog → `J-AMP` terminal → off-board amp → speaker (its
  speaker return uses `J-SPK` wired to IDC 39/40 — stock deck harness).
  Always live; hard-wired past SB1.
- **Path 2 (fallback):** the RTL's I2S transmitter (`i2s_bclk` 19,
  `i2s_lrclk` 20, `i2s_dout` 21) → PCM5102 module header (carried on the
  PCB, fitted only if needed) → `SB1` → same amp. **If Path 1 works, leave
  the PCM5102 unfitted and cut the SB1 trace.**

The bench display test (`docs/display.md`) decides which path ships.

---

## 4. Onboard only — do NOT wire to the cabinet (1.8 V bank)

| Pin | Item | Function |
|---:|---|---|
| 3 | S2 | **Coin + Start 1P** in one press (auto-sequenced) |
| 4 | S1 | **Soft reset** (also re-latches DIP settings) |
| 10 | LED 1 | PLL lock |
| 11 | LED 2 | Left held |
| 13 | LED 3 | Right held |
| 14 | LED 4 | Fire held |
| 15 | LED 5 | Coin or Start activity |
| 16 | LED 6 | Heartbeat |

---

## 5. DIP switches — 2 banks × 8

Switch **ON = closed to GND** (bit = 1). Changes take effect at power-on or
after **S1 reset** — never mid-game. Full tables: `docs/dip-switches.md`.

### Bank on pins 37–44 (RTL `dip_a_n` = original **DIPSW B**)

| Switch | Pin | Setting | off | on |
|---:|---:|---|---|---|
| 1+2 | 37, 38 | Difficulty | off+off = **Medium** | on/off = Hard, off/on = Hardest, on/on = Easy |
| 3 | 39 | unused | | |
| 4 | 40 | Demo sound | **on** (attract audible) | muted |
| 5 | 41 | Freeze test | screen freezes | **normal** |
| 6 | 42 | Rack test | service screens | **normal** |
| 7 | 43 | unused | | |
| 8 | 44 | Cabinet | cocktail | **upright** |

### Bank on pins 45, 46, 47, 51, 27, 28, 29, 30 (RTL `dip_b_n` = original **DIPSW A**)

| Switch | Pin | Setting |
|---:|---:|---|
| 1–3 | 45, 46, 47, 51 | **Coinage** (see below) |
| 4–6 | 27, 28, 29 | **Bonus fighter** (see below) |
| 7–8 | 30 | **Lives**: off+off = 2, on+off = 4, **off+on = 3**, on+on = 5 |

Coinage combos (switches 1/2/3, ON = X):

| 1 | 2 | 3 | Coins per play |
|---|---|---|---|
| | | | free play |
| X | | | 2→3 |
| | X | | 3→1 |
| X | X | | 1→2 |
| | | X | 4→1 |
| X | | X | 1→3 |
| | X | X | 2→1 |
| X | X | X | **1→1 (factory)** |

Bonus fighter combos (switches 4/5/6): none · 30K/every 100K · **20K/70K/every 70K (factory)** · 20K+60K · 20K/60K/every 60K · 30K/120K · 20K/80K · 30K+80K — in switch order 000→111.

### Factory default ON patterns

| Bank | Switches ON | Result |
|---|---|---|
| 37–44 bank | 3, 5, 6, 7, 8 | Medium · demo sound · normal · upright |
| 45–30 bank | 1, 2, 3, 5, 8 | 1 coin 1 play · bonus 20K/70K · 3 lives |

For the NFC deployment: coinage switches 1–3 **all off = free play**, rest at
factory.

---

## 6. Full FPGA pin list (by pin number)

| Pin | Signal | Dir | Function | Status |
|---:|---|---|---|---|
| 3 | `btn_s2_n` | in | S2 coin+start (onboard) | proven |
| 4 | `btn_s1_n` | in | S1 soft reset (onboard) | proven |
| 10–16 | `led_n[0..5]` | out | LEDs (pins 10,11,13,14,15,16) | proven |
| 19 | `i2s_bclk` | out | I2S bit clock → PCM5102 | new |
| 20 | `i2s_lrclk` | out | I2S word select | new |
| 21 | `i2s_dout` | out | I2S data | new |
| 27–30 | `dip_b_n[4..7]` | in | DIP bank B bits 4–7 | new |
| 31 | `joy_n[2]` | in | FIRE (IDC 23) | in game |
| 32 | `joy_n[3]` | in | START 1P (IDC 12) | in game |
| 33 | `btn_start2_n` | in | START 2P (IDC 11) | new |
| 34 | `vol_a_n` | in | VOL line A (IDC 37) | new |
| 35 | `vol_b_n` | in | VOL line B (IDC 38) | new |
| 36 | `nfc_coin_n` | in | NFC tap pulse | new |
| 37–44 | `dip_a_n[0..7]` | in | DIP bank A bits 0–7 | new |
| 45, 46, 47, 51 | `dip_b_n[0..3]` | in | DIP bank B bits 0–3 | new |
| 48 | `joy_n[0]` | in | LEFT (IDC 21) | in game |
| 49 | `joy_n[1]` | in | RIGHT (IDC 22) | in game |
| 50 | `joy_n[4]` | in | Coin 1 (spare, no deck switch) | wired |
| 52 | `clk` | in | 27 MHz oscillator | proven |
| 68/69 | `hdmi_clk_n/p` | out | TMDS clock | proven |
| 70–75 | `hdmi_data_n/p[0..2]` | out | TMDS data | proven |

Header pins 27–51 are now fully allocated. Any future line (e.g. full PN532
UART interface) needs pins from elsewhere on the bit-map, or move the DIP
banks to a 74HC165 shift register (3 pins for all 16 switches).

---

## 7. Bench checklist (open)

1. Gowin build: validate all new `IO_LOC` pins, then record the real header
   (J4/P2) positions next to each new pin in this sheet.
2. CON1 pin-1 orientation (ribbon red stripe).
3. VOL switch: record which of IDC 37/38 grounds on LOW and on HIGH.
4. Grounds: beep IDC 29–32 to IDC 14.
5. PN532 reader circuit: build and test tap → pin 36 pulse.
6. Player flow check: tap → INSERT CREDIT → press START 1P/2P → game starts.
