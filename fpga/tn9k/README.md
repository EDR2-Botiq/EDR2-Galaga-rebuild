# TN9K-Galaga

Standalone Tang Nano 9K prototype of the Galaga core (integrated from the former TN9K-Galaga repo). Full Namco **Galaga** arcade hardware port for the **Sipeed Tang Nano 9K** (`GW1NR-LV9QN88PC6/I5`), ported from `ACG525 Galaga`.

The carrier uses FPGA package pins 76 (SCL) and 77 (SDA) for the shared 3.3 V PCF8574N and 24LC02B/P bus. High scores clear at power-off until the core implements save and restore. [Carrier TODOs](../../docs/handbook.md#carrier-todos)

## Architecture

- **Core (`rtl/galaga_core.sv`)**: Triple-Z80 CPU board (`galaga_cpu_board`), Namco 06xx/51xx/54xx custom I/O & SFX (`galaga_io_06xx`), 3-channel WSG + DSP IIR audio (`galaga_sound`), and tilemap/64-sprite/starfield video renderer (`galaga_video`).
- **Frame-Locked 4-Line Ring Buffer (`rtl/galaga_linebuffer.sv`)**: Replaces the ACG525's 28-BSRAM full framebuffer (which exceeds the GW1NR-9's 26 BSRAM blocks) with a single-BSRAM (2048 × 7-bit) 4-line ring buffer. A Bresenham NCO generates `video_clk` (`512/2275 × 27 MHz = 6.0765 MHz`, `cpu_clk = 3.0382 MHz`) locked to the exact 720×480p59.94 HDMI frame rate (`384 × 264 = 101,376` video clocks per `858 × 525 = 450,450` HDMI pixel clocks) and released at HDMI line `y = 14`, keeping writes 1.0–2.3 lines ahead of HDMI reads with zero tearing or drift.
- **HDMI Output (`boards/tn9k/tn9k_hdmi_output.sv`)**: 720×480p59.94 (CTA VIC 2, 4:3) with 2× rotated viewport (576×448 centered at `(72, 16)`), 50% CRT scanlines, and 48 kHz 16-bit stereo PCM HDMI audio via a single `rPLL` (27 MHz → 135 MHz), `CLKDIV /5`, `OSER10`, and `ELVDS_OBUF`.
- **Controls & cabinet I/O (top-level)**: debounced active-low inputs (L/R/fire, START 1P/2P, NFC Coin 1 pulse, 3-position VOL switch), two 8-way physical DIP banks latched at reset (settings: [DIP switch settings](../../docs/handbook.md#section-dip-switches)), onboard S2 = auto coin+start / S1 = soft reset, and a free-running I2S transmitter (2.25 MHz BCLK / 46.875 kHz LRCLK) routed to the optional MAX98357A — the deployed audio path is the HDMI stream itself (48 kHz PCM to the HDMI monitor).

## Resource Utilization (`GW1NR-LV9QN88PC6/I5`)

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Logic (LUT/ALU/SSRAM) | 6,695 | 8,640 | 78% |
| Registers | 1,748 | 6,693 | 27% |
| BSRAM (18 Kb) | 24 | 26 | 93% |
| DSP | 3.25 | 10 | 33% |
| rPLL | 1 | 2 | 50% |

Timing: **0 setup violations, 0 hold violations** (`pixel_clk` Fmax 41.5 MHz vs 27 MHz, `video_clk` Fmax 42.0 MHz vs 6.08 MHz, `cpu_clk` Fmax 17.6 MHz vs 3.04 MHz (figures carried over from the original repo; not re-verified after integration)).

## Tang Nano 9K Pinout

Technician bench reference (hookup, DIP quick tables, checklist):
[`docs/handbook.md#section-pin-sheet`](../../docs/handbook.md#section-pin-sheet).

Connect each normally open joystick or button switch between its GPIO and board `GND`. The controller inputs are active-low 3.3 V GPIOs with internal pull-ups and use the LCD connector nets. The pin numbers in this table are FPGA package pins.

| Signal | Pin | Bank / IO | Function |
|---|---:|---|---|
| `clk` | 52 | 3.3V | 27 MHz onboard oscillator |
| `btn_s1_n` | 4 | 1.8V | Onboard **S1** — Soft Reset Galaga core (also re-latches the DIP banks) |
| `btn_s2_n` | 3 | 1.8V | Onboard **S2** — Auto Insert Coin + Start 1P |
| `nfc_coin_n` | 57 | 3.3V | Cabinet **Coin 1** from the ESP32 at Grove J5 pin 1, through R16 to J3 pad 22 — one 50 ms open-drain low pulse per accepted tap, followed by at least 100 ms released high at the default setting, adds `NFC_COINS_PER_TAP` coins (top-level parameter, default 1); **never auto-starts** |
| `vol_a_n` | 25 | 3.3V | Cabinet **VOL** switch line A (IDC 37) — 3-position LOW/MED/HIGH; both lines open = MED (confirmed), A/B = LOW/HIGH assignment unconfirmed. LOW/HIGH contact identity awaits bench confirmation |
| `vol_b_n` | 26 | 3.3V | Cabinet **VOL** switch line B (IDC 38) |
| `btn_start2_n` | 51 | 3.3V | External **Start 2P** |
| `joy_n[0]` | 34 | 3.3V | External **Left** |
| `joy_n[1]` | 33 | 3.3V | External **Right** |
| `joy_n[2]` | 29 | 3.3V | External **Fire** |
| `joy_n[3]` | 42 | 3.3V | External **Start 1P** |
| `save_scl` / `save_sda` | 76 / 77 | 3.3V | Shared open-drain I²C, J3 pads 38 / 39, external 4.7 kΩ pull-ups |
| `dip_a[0..7]` | U6 P7,6,4,5,1,3,2,0 | 3.3V | **SWB** — switch ON = 1; latched while the core is in reset |
| `dip_b[0..7]` | U5 P7,6,4,5,1,3,2,0 | 3.3V | **SWA** — switch ON = 1; latched while the core is in reset |
| `i2s_bclk` | 27 | 3.3V | I2S bit clock (2.25 MHz) to carrier MAX98357A |
| `i2s_lrclk` | 28 | 3.3V | I2S word select (46.875 kHz frame) |
| `i2s_dout` | 30 | 3.3V | I2S serial data (16-bit mono duplicated to both channels) |
| `led_n[0..5]` | 10, 11, 13, 14, 15, 16 | 1.8V | Active-low LEDs: PLL Lock, Left, Right, Fire, Coin/Start, Heartbeat |
| `hdmi_clk_p/n` | 69 / 68 | 3.3V | HDMI TMDS Clock |
| `hdmi_data_p/n[0]` | 71 / 70 | 3.3V | HDMI TMDS Data 0 |
| `hdmi_data_p/n[1]` | 73 / 72 | 3.3V | HDMI TMDS Data 1 |
| `hdmi_data_p/n[2]` | 75 / 74 | 3.3V | HDMI TMDS Data 2 |

DIP switch settings, switch by switch (coinage, bonus life, lives,
difficulty, demo sound, freeze, rack test, cabinet type): see
[`docs/handbook.md#section-dip-switches`](../../docs/handbook.md#section-dip-switches). The RTL port names are
swapped vs the original board silk — `dip_a` carries original **DIPSW B**
(difficulty bank), `dip_b` carries original **DIPSW A** (coinage bank).
Factory-default ON patterns: bank `dip_b` = switches 1, 2, 3, 5, 8
(`8'h97`); bank `dip_a` = switches 3, 5, 6, 7, 8 (`8'hF4`).

SWA is at 7-bit I²C address 0x20, SWB at 0x21 and the EEPROM at 0x50. J4 has no coin or power input. The core’s Coin 2 input is tied low. The onboard S2 bench shortcut generates Coin 1 followed by START 1P. The decoded volume contacts currently leave PCM gain fixed.

The revised carrier pin assignments need a matching FPGA build and a bench check of the deck controls, NFC input and speaker audio.

## Build & Flash

From `fpga/tn9k`, place the Galaga ROMs in `ROMS/galaga` or pass their folder with `-RomDirectory`. The script prepares the ROM images and runs Gowin synthesis and place-and-route:

```powershell
.\boards\tn9k\Build-Galaga.ps1
```

Output bitstream: `build\galaga_tn9k\impl\pnr\galaga_tn9k.fs`

Program the Tang Nano 9K with the **Gowin Programmer GUI** (verified working on this board, 2026-12-05):
Access Mode **Embedded Flash Mode**, Operation **embFlash Erase,Program**, file `build\galaga_tn9k\impl\pnr\galaga_tn9k.fs`
(see `docs/img/gowin-programmer-embflash.png`). The GUI reaches the board as cable `USB Debugger A` at 15 MHz.

Notes from bring-up:
- The board boots from the **embedded** flash. Writing the external SPI flash (operation 13) verifies but the board does not boot from it.
- `programmer_cli` with its default cable (`Gowin USB Cable(FT2CH)` at 2.5 MHz) failed embedded-flash writes. Close the GUI first (it holds the USB cable), then use `--cable-index 4 --location <usb location from --scan-cables F> --frequency 15000000`. The CLI route is untested end to end.
- SRAM load (volatile, quick test): `--operation_index 2`.
- Set `PYTHONIOENCODING=utf-8` if the CLI crashes with a `surrogateescape` error.
