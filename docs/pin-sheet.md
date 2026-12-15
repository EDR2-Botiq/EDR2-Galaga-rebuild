# Pin sheet — Tang Nano 9K Galaga prototype

**Bench reference. Source of truth: `fpga/tn9k/boards/tn9k/galaga.cst`.**
Detailed docs: `docs/controls-pin-map.md` (ribbon mapping),
`docs/dip-switches.md` (settings), `docs/controls-pinout.md` (deck side).

Status 2026-12-15: pins 31, 32, 48, 49 + onboard S1/S2/LEDs are **proven on
hardware**. Active `galaga.cst` pins (including `nfc_coin_n` on pin 36) pass
Gowin `V1.9.12.04` P&R cleanly (2026-12-15). The disabled/reserved pins below
remain to be validated by Gowin P&R and the Sipeed 9K bit-map once re-enabled.

> **DISABLED for now (pins RESERVED for future use):** START 2P (33), VOL
> switch (34, 35), both DIP banks (37-42, 53, 54 and 55-57, 51, 27-30) and
> I2S audio (25, 26, 63). Their ports are removed from the RTL and their pins
> are unassigned in `galaga.cst`. The RTL currently hardwires factory defaults
> (`dip_a` = 8'hF4, `dip_b` = 8'h97: Medium, attract sound on, upright,
> 1 coin 1 play, bonus 20K/70K, 3 lives; set `dip_b_l = 8'h90` for Free Play),
> MEDIUM volume, no START 2P, and HDMI-only audio. Do not wire these yet; the
> sections below describing them are the planned mapping, to be restored when
> re-enabled.

---

## 1. Rules before wiring

1. **Every external input is a passive switch to GND.** Never feed voltage
   into an FPGA pin. Inputs are active-low with internal pull-ups: pin reads
   0 = pressed / ON, 1 = released / OFF.
2. **Never connect anything to the 1.8 V bank** (onboard S1, S2, LEDs —
   pins 3, 4, 10, 11, 13, 14, 15, 16). Cabinet wiring uses 3.3 V pins only.
   The socket also exposes eight 1.8 V signals on **J3 pads 40–47** (FPGA package pins 79–86). All eight are intentional no-connects on the carrier. The 24 input pull-ups and four ESD-array rail pins use the Tang's 3.3 V output on J3 pad 25. J3 pad 26 is ground and pad 31 is the Tang's 5 V power input. These are **socket pad numbers**. [Sipeed Tang Nano 9K schematic, GW1NR sheet](https://learn.lushaylabs.com/content/files/2022/08/Tang_Nano_9K_3672_schematic.pdf#page=2)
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
| 21 | **Joystick LEFT** | 48 | `left_n` | in game | |
| 22 | **Joystick RIGHT** | 49 | `right_n` | in game | |
| 23 | **FIRE** | 31 | `fire_n` | in game | |
| 12 | **START 1P** | 32 | `start1_n` | in game | |
| 11 | **START 2P** | — | disabled (pin 33 reserved) | — | |
| 37 | **VOL line A** (3-pos switch) | — | disabled (pin 34 reserved) | — | both 37+38 open = MED (confirmed) |
| 38 | **VOL line B** (3-pos switch) | — | disabled (pin 35 reserved) | — | which line = LOW vs HIGH: bench test |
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

Each tap = `NFC_COINS_PER_TAP` coins (top-level parameter, default 1),
~50 ms stability-debounced, emitting 50 ms coin pulses with a 250 ms lockout
per coin. **Taps never auto-start** — the player presses START 1P or 2P. (Full
PN532 UART interface is reserved for later; pins TBD, see `docs/nfc-coin.md`.)

### I2S audio pins (pins 25/26/63) — dual-path option, DNP per bench

The off-board PAM8403 takes left and right line inputs from J-AMP and power from J8. JP3 (left) and JP4 (right) select one source each. Fit both shunts at 1–2 for the HDMI display driver's line output on J11. Fit both at 2–3 for the optional PCM5102 module on J10. J-SPK carries one amplifier channel's differential output to IDC 39/40. The I²S package pins are 25 (BCLK), 26 (LRCLK) and 63 (DATA).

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

### Bank on pins 37–42, 53, 54 (RTL `dip_a_n` = original **DIPSW B**)

| Switch | Pin | Setting | off | on |
|---:|---:|---|---|---|
| 1+2 | 37, 38 | Difficulty | off+off = **Medium** | on/off = Hard, off/on = Hardest, on+on = Easy |
| 3 | 39 | unused | | |
| 4 | 40 | Demo sound | **on** (attract audible) | muted |
| 5 | 41 | Freeze test | screen freezes | **normal** |
| 6 | 42 | Rack test | service screens | **normal** |
| 7 | 53 | unused | | |
| 8 | 54 | Cabinet | cocktail | **upright** |

### Bank on pins 55, 56, 57, 51, 27, 28, 29, 30 (RTL `dip_b_n` = original **DIPSW A**)

| Switch | Pin | Setting |
|---:|---:|---|
| 1–3 | 55, 56, 57 | **Coinage** (see below) |
| 4–6 | 51, 27, 28 | **Bonus fighter** (see below) |
| 7–8 | 29, 30 | **Lives**: off+off = 2, on+off = 4, **off+on = 3**, on+on = 5 |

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
| 37–42, 53, 54 bank | 3, 5, 6, 7, 8 | Medium · demo sound · normal · upright |
| SW2 bank | 1, 2, 3, 5, 8 | 1 coin 1 play · bonus 20K/70K · 3 lives |

For the NFC deployment: coinage switches 1–3 **all off = free play**, rest at
factory.

---

## 6. Full FPGA pin list (by pin number)

| Pin | Signal | Dir | Function | Status |
|---:|---|---|---|---|
| 3 | `btn_s2_n` | in | S2 coin+start (onboard) | proven |
| 4 | `btn_s1_n` | in | S1 soft reset (onboard) | proven |
| 10–16 | `led_n[0..5]` | out | LEDs (pins 10,11,13,14,15,16) | proven |
| 25 | `i2s_bclk` | out | I2S bit clock → PCM5102 | reserved (disabled) |
| 26 | `i2s_lrclk` | out | I2S word select | reserved (disabled) |
| 63 | `i2s_dout` | out | I2S data | reserved (disabled) |
| 27–30 | `dip_b_n[4..7]` | in | DIP bank B bits 4–7 | reserved (disabled) |
| 31 | `fire_n` | in | FIRE (IDC 23) | in game |
| 32 | `start1_n` | in | START 1P (IDC 12) | in game |
| 33 | `btn_start2_n` | in | START 2P (IDC 11) | reserved (disabled) |
| 34 | `vol_a_n` | in | VOL line A (IDC 37) | reserved (disabled) |
| 35 | `vol_b_n` | in | VOL line B (IDC 38) | reserved (disabled) |
| 36 | `nfc_coin_n` | in | NFC tap pulse | P&R verified |
| 37–42, 53, 54 | `dip_a_n[0..7]` | in | DIP bank A bits 0–7 | reserved (disabled) |
| 55, 56, 57, 51 | `dip_b_n[0..3]` | in | DIP bank B bits 0–3 | reserved (disabled) |
| 48 | `left_n` | in | LEFT (IDC 21) | in game |
| 49 | `right_n` | in | RIGHT (IDC 22) | in game |
| 50 | `coin1_n` | in | Coin 1 (spare, no deck switch) | P&R verified (internal pull-up) |
| 52 | `clk` | in | 27 MHz oscillator | proven |
| 68/69 | `hdmi_clk_n/p` | out | TMDS clock | proven |
| 70–75 | `hdmi_data_n/p[0..2]` | out | TMDS data | proven |

See the carrier socket table in `docs/adapter-pcb.md` for physical J3 pad numbers. Package pin 50 is an RTL spare with an internal pull-up and no carrier connection.

---

## 7. Bench checklist (open)

1. Active `galaga.cst` pins (including `nfc_coin_n` pin 36) pass Gowin `V1.9.12.04` P&R (2026-12-15); validate reserved pins once re-enabled, and record real header (J4/P2) positions next to each new pin in this sheet.
2. CON1 pin-1 orientation (ribbon red stripe).
3. VOL switch: record which of IDC 37/38 grounds on LOW and on HIGH.
4. Grounds: beep IDC 29–32 to IDC 14.
5. PN532 reader circuit: build and test tap → pin 36 pulse.
6. Player flow check: tap → INSERT CREDIT → press START 1P/2P → game starts.