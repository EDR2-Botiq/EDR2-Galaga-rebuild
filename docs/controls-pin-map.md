# Galaga controls: cabinet ribbon to Tang Nano 9K pins

Prototype core `fpga/tn9k` (pins from `fpga/tn9k/boards/tn9k/galaga.cst`).
Cabinet ribbon pins from `controls-pinout.md`, traced 2026-12-03 by Swee Seng.
Pin numbers are FPGA package pins.

## Control to pin

| Control | IDC pin | FPGA pin | Signal | Bank | Note |
|---|---:|---:|---|---|---|
| Left or Right | 21 | 48 or 49 | `joy_n[0]` / `joy_n[1]` | 3.3V | Direction unconfirmed |
| Right or Left | 22 | 49 or 48 | `joy_n[1]` / `joy_n[0]` | 3.3V | Direction unconfirmed |
| FIRE | 23 | 31 | `joy_n[2]` | 3.3V | Confirmed |
| START 1P | 12 | 32 | `joy_n[3]` | 3.3V | Confirmed |
| START 2P | 11 | none | none | - | Not in prototype |
| Coin | none | 50 | `joy_n[4]` | 3.3V | No coin switch on deck; S1 (pin 4) auto-inserts coin + Start, or use the NFC coin (`nfc-coin.md`) |
| Ground | 14, 18 | board GND | - | - | 29-32 probable, unchecked |
| Volume, power, speaker | 35-40 | none | none | - | Handled by the carrier |

## All prototype pins

| Signal | Pin | Bank | Function |
|---|---|---|---|
| `clk` | 52 | 3.3V | 27 MHz oscillator |
| `btn_s1_n` | 4 | 1.8V | Onboard S1: auto coin + Start 1P |
| `btn_s2_n` | 3 | 1.8V | Onboard S2: soft reset |
| `joy_n[0..4]` | 48, 49, 31, 32, 50 | 3.3V | Left, Right, Fire, Start 1P, Coin 1 |
| `led_n[0..5]` | 10, 11, 13, 14, 15, 16 | 1.8V | PLL lock, Left, Right, Fire, Coin/Start, heartbeat (active-low) |
| `hdmi_clk_p/n` | 69 / 68 | 3.3V | TMDS clock |
| `hdmi_data_p/n[0..2]` | 71/70, 73/72, 75/74 | 3.3V | TMDS data 0, 1, 2 |

## Wiring

Each switch goes between its GPIO and GND; the inputs are active-low with
internal pull-ups. Do not connect the 1.8 V pins (S1, S2, LEDs) to the cabinet.
If the stick works backwards, swap the `joy_n[0]` / `joy_n[1]` wires or their
`IO_LOC` lines in `galaga.cst`.
