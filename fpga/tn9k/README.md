# TN9K-Galaga

Standalone Tang Nano 9K prototype of the Galaga core (integrated from the former TN9K-Galaga repo; independent of the carrier board work). Full Namco **Galaga** arcade hardware port for the **Sipeed Tang Nano 9K** (`GW1NR-LV9QN88PC6/I5`), ported from `ACG525 Galaga`.

The carrier reserves FPGA package pins 76 (SCL) and 77 (SDA) for the 3.3 V 24LC02B/P EEPROM. High scores clear at power-off until the core implements save and restore. [Carrier TODOs](../../docs/handbook.md#carrier-todos)

## Architecture

- **Core (`rtl/galaga_core.sv`)**: Triple-Z80 CPU board (`galaga_cpu_board`), Namco 06xx/51xx/54xx custom I/O & SFX (`galaga_io_06xx`), 3-channel WSG + DSP IIR audio (`galaga_sound`), and tilemap/64-sprite/starfield video renderer (`galaga_video`).
- **Frame-Locked 4-Line Ring Buffer (`rtl/galaga_linebuffer.sv`)**: Replaces the ACG525's 28-BSRAM full framebuffer (which exceeds the GW1NR-9's 26 BSRAM blocks) with a single-BSRAM (2048 × 7-bit) 4-line ring buffer. A Bresenham NCO generates `video_clk` (`512/2275 × 27 MHz = 6.0765 MHz`, `cpu_clk = 3.0382 MHz`) locked to the exact 720×480p59.94 HDMI frame rate (`384 × 264 = 101,376` video clocks per `858 × 525 = 450,450` HDMI pixel clocks) and released at HDMI line `y = 14`, keeping writes 1.0–2.3 lines ahead of HDMI reads with zero tearing or drift.
- **HDMI Output (`boards/tn9k/tn9k_hdmi_output.sv`)**: 720×480p59.94 (CTA VIC 2, 4:3) with 2× rotated viewport (576×448 centered at `(72, 16)`), 50% CRT scanlines, and 48 kHz 16-bit stereo PCM HDMI audio via a single `rPLL` (27 MHz → 135 MHz), `CLKDIV /5`, `OSER10`, and `ELVDS_OBUF`.
- **Controls & cabinet I/O (top-level)**: debounced active-low inputs (L/R/fire, START 1P/2P, coin, NFC tap pulse, 3-position VOL switch), two 8-way physical DIP banks latched at reset (settings: [DIP switch settings](../../docs/handbook.md#section-dip-switches)), onboard S2 = auto coin+start / S1 = soft reset, and a free-running I2S transmitter (2.25 MHz BCLK / 46.875 kHz LRCLK) routed to the optional MAX98357A — the deployed audio path is the HDMI stream itself (48 kHz PCM to the HDMI monitor).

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
| `nfc_coin_n` | 36 | 3.3V | External **NFC coin tap** from the PN532 reader circuit — one pulse per tap adds `NFC_COINS_PER_TAP` coins (top-level parameter, default 1); **never auto-starts** |
| `vol_a_n` | 34 | 3.3V | Cabinet **VOL** switch line A (IDC 37) — 3-position LOW/MED/HIGH; both lines open = MED (confirmed), A/B = LOW/HIGH assignment unconfirmed. LOW/HIGH contact identity awaits bench confirmation |
| `vol_b_n` | 35 | 3.3V | Cabinet **VOL** switch line B (IDC 38) |
| `btn_start2_n` | 33 | 3.3V | External **Start 2P** |
| `joy_n[0]` | 48 | 3.3V | External **Left** (SPI LCD P2 pin 8, CS) |
| `joy_n[1]` | 49 | 3.3V | External **Right** (SPI LCD P2 pin 4, RS) |
| `joy_n[2]` | 31 | 3.3V | External **Fire** (RGB LCD J4 pin 38, YD) |
| `joy_n[3]` | 32 | 3.3V | External **Start 1P** (RGB LCD J4 pin 37, XR) |
| `joy_n[4]` | 50 | 3.3V | External **Coin 1** (RGB LCD J4 pin 40, YU) |
| `dip_a_n[0..7]` | 37, 38, 39, 40, 41, 42, 53, 54 | 3.3V | **DIP bank A** — switch ON = 1; latched while the core is in reset |
| `dip_b_n[0..7]` | 55, 56, 57, 51, 27, 28, 29, 30 | 3.3V | **DIP bank B** — switch ON = 1; latched while the core is in reset |
| `i2s_bclk` | 25 | 3.3V | I2S bit clock (2.25 MHz) to carrier MAX98357A |
| `i2s_lrclk` | 26 | 3.3V | I2S word select (46.875 kHz frame) |
| `i2s_dout` | 63 | 3.3V | I2S serial data (16-bit mono duplicated to both channels) |
| `led_n[0..5]` | 10, 11, 13, 14, 15, 16 | 1.8V | Active-low LEDs: PLL Lock, Left, Right, Fire, Coin/Start, Heartbeat |
| `hdmi_clk_p/n` | 69 / 68 | 3.3V | HDMI TMDS Clock |
| `hdmi_data_p/n[0]` | 71 / 70 | 3.3V | HDMI TMDS Data 0 |
| `hdmi_data_p/n[1]` | 73 / 72 | 3.3V | HDMI TMDS Data 1 |
| `hdmi_data_p/n[2]` | 75 / 74 | 3.3V | HDMI TMDS Data 2 |

DIP switch settings, switch by switch (coinage, bonus life, lives,
difficulty, demo sound, freeze, rack test, cabinet type): see
[`docs/handbook.md#section-dip-switches`](../../docs/handbook.md#section-dip-switches). The RTL port names are
swapped vs the original board silk — `dip_a_n` carries original **DIPSW B**
(difficulty bank), `dip_b_n` carries original **DIPSW A** (coinage bank).
Factory-default ON patterns: bank `dip_b_n` = switches 1, 2, 3, 5, 8
(`8'h97`); bank `dip_a_n` = switches 3, 5, 6, 7, 8 (`8'hF4`).

**Unverified pins:** `btn_start2_n` (33), `vol_high_n`/`vol_low_n` (34/35),
`nfc_coin_n` (36), the DIP banks and I2S (25/26/63) are mapped to carrier J3 pads and have not been through a Gowin P&R run yet
(PnR rejects invalid `IO_LOC` pins immediately). Cross-check the Sipeed
9K bit-map and the header positions before wiring; remap as needed if the
build flags any pin.

## Build & Flash

Build the bitstream (converts ROMs from `ROMS/galaga` and runs Gowin synthesis + P&R):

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
