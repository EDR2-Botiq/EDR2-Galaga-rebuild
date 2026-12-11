# Galaga controls: cabinet ribbon to Tang Nano 9K pins

**Technician one-page hookup sheet: `docs/pin-sheet.md`** — start there for
wiring; this doc has the trace detail.

Prototype core `fpga/tn9k` (pins from `fpga/tn9k/boards/tn9k/galaga.cst`).
Cabinet ribbon pins from `controls-pinout.md`, traced 2026-12-03 by Swee Seng.
Pin numbers are FPGA package pins.

> **DISABLED for now (pins RESERVED for future use):** START 2P (33), VOL
> switch (34, 35), both DIP banks (37-42, 53, 54 and 55-57, 51, 27-30) and
> I2S audio (25, 26, 63). Their ports are removed from the RTL and their pins
> are unassigned in `galaga.cst`. The RTL uses the factory DIP defaults
> (`dip_a` = 8'hF4, `dip_b` = 8'h97: Medium, attract sound on, upright,
> 1 coin 1 play, bonus 20K/70K, 3 lives), MEDIUM volume, no START 2P, and
> HDMI-only audio. Do not wire these yet; the sections below describing them
> are the planned mapping, to be restored when re-enabled.

## Control to pin

| Control | IDC pin | FPGA pin | Signal | Bank | Note |
|---|---:|---:|---|---|---|
| Left | 21 | 48 | `left_n` | 3.3V | Confirmed in game |
| Right | 22 | 49 | `right_n` | 3.3V | Confirmed in game |
| FIRE | 23 | 31 | `fire_n` | 3.3V | Confirmed in game |
| START 1P | 12 | 32 | `start1_n` | 3.3V | Confirmed in game |
| START 2P | 11 | 33 | `btn_start2_n` | 3.3V | Added in RTL 2026-12-07 |
| VOL (3-pos switch) | 37 / 38 | 34 / 35 | `vol_a_n` / `vol_b_n` | 3.3V | LOW / MED / HIGH. Both lines open = MED (confirmed 2026-12-07); each extreme grounds one line — which of A/B is LOW vs HIGH unconfirmed |
| NFC coin tap | none | 36 | `nfc_coin_n` | 3.3V | One pulse per tap from the PN532 reader circuit = `NFC_COINS_PER_TAP` coins (default 1). **No auto start** — press START 1P/2P to play |
| Ground | 14, 18 | board GND | - | - | 29-32 probable, unchecked |
| Volume, power, speaker | 35-40 | none | none | - | Volume buttons now land on 9K pins (above); power and speaker handled by the carrier |

Onboard buttons: **S2** = auto Insert Coin + Start 1P; **S1** = soft reset
(also re-latches the DIP banks). Two 8-way DIP banks (16 switches) sit on
pins 37–42, 53, 54 (bank A) and 55/56/57/51/27/28/29/30 (bank B); I2S audio for the
carrier's PCM5102 uses pins 25/26/63.

## All prototype pins

| Signal | Pin | Bank | Function |
|---|---|---|---|
| `clk` | 52 | 3.3V | 27 MHz oscillator |
| `btn_s1_n` | 4 | 1.8V | Onboard S1: soft reset (re-latches DIP banks) |
| `btn_s2_n` | 3 | 1.8V | Onboard S2: auto coin + Start 1P |
| `left_n`, `right_n`, `fire_n`, `start1_n`, `coin1_n` | 48, 49, 31, 32, 50 | 3.3V | Left, Right, Fire, Start 1P, Coin 1 |
| `btn_start2_n` | 33 | 3.3V | Start 2P |
| `vol_a_n` / `vol_b_n` | 34 / 35 | 3.3V | VOL 3-position switch lines A/B (LOW/MED/HIGH) |
| `nfc_coin_n` | 36 | 3.3V | NFC coin tap pulse (PN532 reader circuit) |
| `dip_a_n[0..7]` | 37, 38, 39, 40, 41, 42, 53, 54 | 3.3V | RTL bank `dip_a_n` = original **DIPSW B**: difficulty, demo sound, freeze, rack test, cabinet — see `docs/dip-switches.md` |
| `dip_b_n[0..7]` | 55, 56, 57, 51, 27, 28, 29, 30 | 3.3V | RTL bank `dip_b_n` = original **DIPSW A**: coinage, bonus life, lives — see `docs/dip-switches.md` |
| `i2s_bclk/lrclk/dout` | 25 / 26 / 63 | 3.3V | I2S spare output (46.875 kHz) — audio path is now HDMI→driver board; I2S = fallback only |
| `led_n[0..5]` | 10, 11, 13, 14, 15, 16 | 1.8V | PLL lock, Left, Right, Fire, Coin/Start, heartbeat (active-low) |
| `hdmi_clk_p/n` | 69 / 68 | 3.3V | TMDS clock |
| `hdmi_data_p/n[0..2]` | 71/70, 73/72, 75/74 | 3.3V | TMDS data 0, 1, 2 |

## Wiring

Each switch goes between its GPIO and GND; the inputs are active-low with
internal pull-ups. Do not connect the 1.8 V pins (S1, S2, LEDs) to the cabinet.
Left, Right, FIRE and START 1P all verified in game on the actual machine
2026-12-07 by Victor, Billy and Terence: `left_n` = Left, `right_n` = Right.
All pins added on 2026-12-07 (START 2P, VOL, NFC, DIP banks, I2S) are
mapped to carrier J3 pads and unverified on the bench — run a Gowin build and check the Sipeed
bit-map before wiring them.
