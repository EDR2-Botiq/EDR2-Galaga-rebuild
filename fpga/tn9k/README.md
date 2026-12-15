# TN9K-Galaga

Standalone Tang Nano 9K prototype of the Galaga core (integrated from the former TN9K-Galaga repo; independent of the carrier board work). Full Namco **Galaga** arcade hardware port for the **Sipeed Tang Nano 9K** (`GW1NR-LV9QN88PC6/I5`), ported from `ACG525 Galaga`.

## Architecture

- **Core (`rtl/galaga_core.sv`)**: Triple-Z80 CPU board (`galaga_cpu_board`), Namco 06xx/51xx/54xx custom I/O & SFX (`galaga_io_06xx` + full Fujitsu `MB8844` 4-bit MCU soft-core in `mb8844.sv` executing `54xx.bin` + 3 parallel MFB bandpass biquad filters in `galaga_54xx.sv`), 3-channel WSG + DSP IIR audio (`galaga_sound`), and tilemap/64-sprite/starfield video renderer (`galaga_video` with authentic Namco 05xx 16-bit LFSR starfield and single-BSRAM line-tagged sprite line buffer).
- **Frame-Locked 4-Line Ring Buffer (`rtl/galaga_linebuffer.sv`)**: Replaces the ACG525's 28-BSRAM full framebuffer (which exceeds the GW1NR-9's 26 BSRAM blocks) with a single-BSRAM (2048 × 7-bit) 4-line ring buffer. A Bresenham NCO generates `video_clk` (`512/2275 × 27 MHz = 6.0765 MHz`, `cpu_clk = 3.0382 MHz`) locked to the exact 720×480p59.94 HDMI frame rate (`384 × 264 = 101,376` video clocks per `858 × 525 = 450,450` HDMI pixel clocks) and released at HDMI line `y = 14`, keeping writes 1.0–2.3 lines ahead of HDMI reads with zero tearing or drift.
- **HDMI Output (`boards/tn9k/tn9k_hdmi_output.sv`)**: 720×480p59.94 (CTA VIC 2, 4:3) with 2× rotated viewport (576×448 centered at `(72, 16)`), 50% CRT scanlines, and 48 kHz 16-bit stereo PCM HDMI audio via a single `rPLL` (27 MHz → 135 MHz), `CLKDIV /5`, `OSER10`, and `ELVDS_OBUF`.
- **Controls & cabinet I/O (top-level)**: debounced active-low inputs (L/R/fire, START 1P, coin, NFC tap pulse), onboard S2 = auto coin+start / S1 = soft reset. Physical DIP banks, 3-position VOL switch, START 2P, and spare I2S output are **currently disabled** (pins reserved): the RTL hardwires factory defaults (**1 coin 1 play**, `dip_b = 8'h97`, `dip_a = 8'hF4`; set `dip_b_l = 8'h90` for Free Play) and MEDIUM volume; the deployed audio path is the HDMI stream itself (48 kHz PCM → LCD driver board → PAM8403).

## Resource Utilization (`GW1NR-LV9QN88PC6/I5`)

Verified with Gowin EDA `V1.9.12.04` (2026-12-15):

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Logic (LUT/ALU/SSRAM) | 7,523 | 8,640 | 88% |
| Registers | 1,987 | 6,693 | 30% |
| BSRAM (18 Kb) | 23 | 26 | 89% |
| DSP | 8.75 | 10 | 88% |
| rPLL | 1 | 2 | 50% |

Timing: **0 setup violations, 0 hold violations** (`clk_27m` Fmax `216.75 MHz` vs `27 MHz`, `pixel_clk` Fmax `41.14 MHz` vs `27 MHz`, `video_clk` Fmax `41.70 MHz` vs `6.75 MHz` constraint / `6.08 MHz` NCO, `cpu_clk` Fmax `18.64 MHz` vs `3.375 MHz` constraint / `3.04 MHz` NCO).

## Tang Nano 9K Pinout

Technician bench reference (hookup, DIP quick tables, checklist):
[`docs/pin-sheet.md`](../../docs/pin-sheet.md).

Connect each normally open joystick or button switch between its GPIO and board `GND`. The controller inputs are active-low 3.3 V GPIOs with internal pull-ups and use the LCD connector nets. The pin numbers in this table are FPGA package pins.

| Signal | Pin | Bank / IO | Function |
|---|---:|---|---|
| `clk` | 52 | 3.3V | 27 MHz onboard oscillator |
| `btn_s1_n` | 4 | 1.8V | Onboard **S1** — Soft Reset Galaga core (also re-latches the DIP banks) |
| `btn_s2_n` | 3 | 1.8V | Onboard **S2** — Auto Insert Coin + Start 1P |
| `nfc_coin_n` | 36 | 3.3V | External **NFC coin tap** from the PN532 reader circuit — one pulse per tap adds `NFC_COINS_PER_TAP` coins (top-level parameter, default 1); **never auto-starts** |
| ~~`vol_a_n`~~ **(disabled — no pin assigned)** | 34 | 3.3V | Cabinet **VOL** switch line A (IDC 37) — 3-position LOW/MED/HIGH; both lines open = MED (confirmed), A/B = LOW/HIGH assignment unconfirmed. Unused in prototype (amp pot) |
| ~~`vol_b_n`~~ **(disabled — no pin assigned)** | 35 | 3.3V | Cabinet **VOL** switch line B (IDC 38) |
| ~~`btn_start2_n`~~ **(disabled, pin reserved)** | 33 | 3.3V | External **Start 2P** |
| `left_n` | 48 | 3.3V | External **Left** (SPI LCD P2 pin 8, CS) |
| `right_n` | 49 | 3.3V | External **Right** (SPI LCD P2 pin 4, RS) |
| `fire_n` | 31 | 3.3V | External **Fire** (RGB LCD J4 pin 38, YD) |
| `start1_n` | 32 | 3.3V | External **Start 1P** (RGB LCD J4 pin 37, XR) |
| `coin1_n` | 50 | 3.3V | External **Coin 1** (RGB LCD J4 pin 40, YU) |
| ~~`dip_a_n[0..7]`~~ **(disabled — no pin assigned)** | 37, 38, 39, 40, 41, 42, 53, 54 | 3.3V | **DIP bank A** — switch ON = 1; latched while the core is in reset |
| ~~`dip_b_n[0..7]`~~ **(disabled — no pin assigned)** | 55, 56, 57, 51, 27, 28, 29, 30 | 3.3V | **DIP bank B** — switch ON = 1; latched while the core is in reset |
| ~~`i2s_bclk`~~ **(disabled, pin reserved)** | 25 | 3.3V | I2S bit clock (2.25 MHz) to carrier PCM5102 |
| ~~`i2s_lrclk`~~ **(disabled, pin reserved)** | 26 | 3.3V | I2S word select (46.875 kHz frame) |
| ~~`i2s_dout`~~ **(disabled, pin reserved)** | 63 | 3.3V | I2S serial data (16-bit mono duplicated to both channels) |
| `led_n[0..5]` | 10, 11, 13, 14, 15, 16 | 1.8V | Active-low LEDs: PLL Lock, Left, Right, Fire, Coin/Start, Heartbeat |
| `hdmi_clk_p/n` | 69 / 68 | 3.3V | HDMI TMDS Clock |
| `hdmi_data_p/n[0]` | 71 / 70 | 3.3V | HDMI TMDS Data 0 |
| `hdmi_data_p/n[1]` | 73 / 72 | 3.3V | HDMI TMDS Data 1 |
| `hdmi_data_p/n[2]` | 75 / 74 | 3.3V | HDMI TMDS Data 2 |

DIP switch settings, switch by switch (coinage, bonus life, lives,
difficulty, demo sound, freeze, rack test, cabinet type): see
[`docs/dip-switches.md`](../../docs/dip-switches.md). The RTL port names are
swapped vs the original board silk — `dip_a_n` carries original **DIPSW B**
(difficulty bank), `dip_b_n` carries original **DIPSW A** (coinage bank).
Factory-default sticker ON patterns: bank `dip_b_n` = switches 1, 2, 3, 5, 8
(`8'h97`); bank `dip_a_n` = switches 3, 5, 6, 7, 8 (`8'hF4`). The prototype RTL
currently hardwires these factory defaults (`dip_b = 8'h97` = 1 coin 1 play,
`dip_a = 8'hF4`; set `dip_b_l = 8'h90` in `galaga_tn9k_top.sv` for Free Play).

**Pin status:** All active `galaga.cst` pins (including `nfc_coin_n` on pin 36)
pass Gowin `V1.9.12.04` P&R cleanly (2026-12-15). The disabled/reserved pins
(`btn_start2_n` 33, `vol_a_n`/`vol_b_n` 34/35, DIP banks, and I2S 25/26/63)
are mapped to carrier J3 pads and remain to be validated by P&R when re-enabled.

## Build & Flash

Full contributor programming guide (GUI, CLI, verification, and troubleshooting):
[`docs/programming.md`](../../docs/programming.md).

Build the bitstream (converts ROMs from `ROMS/galaga` and runs Gowin synthesis + P&R):

```powershell
& ".\boards\tn9k\Build-Galaga.ps1"
```

Output bitstream: `build\galaga_tn9k\impl\pnr\galaga_tn9k.fs`

### Flashing via CLI (verified end-to-end, 2026-12-15)

Close Gowin Programmer GUI first (it holds an exclusive USB cable lock). Both
volatile **SRAM** and persistent **Embedded Flash** work via the skill helper
script or `programmer_cli.exe` (`--cable-index 4` = `USB Debugger A` at `15MHz`):

```powershell
# Helper script (auto-detects USB Debugger A location and checks for wedged bridge)
& "..\..\\.agents\skills\tn9k-flashing\scripts\Flash-Tn9k.ps1" -Target SRAM -Verify
& "..\..\\.agents\skills\tn9k-flashing\scripts\Flash-Tn9k.ps1" -Target Flash -Verify

# Direct programmer_cli.exe commands
$env:PYTHONIOENCODING = 'utf-8'
& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" `
  --device GW1NR-9C --cable-index 4 --frequency 15MHz --operation_index 4 `
  --fsFile "build\galaga_tn9k\impl\pnr\galaga_tn9k.fs"   # SRAM Program and Verify

& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" `
  --device GW1NR-9C --cable-index 4 --frequency 15MHz --operation_index 6 `
  --fsFile "build\galaga_tn9k\impl\pnr\galaga_tn9k.fs"   # embFlash Erase,Program,Verify
```

### Flashing via Gowin Programmer GUI

Access Mode **Embedded Flash Mode** (persistent) or **SRAM Mode** (volatile),
Operation **embFlash Erase,Program** (or **SRAM Program**), cable
`USB Debugger A` at `15 MHz`, device `GW1NR-9C`, file
`build\galaga_tn9k\impl\pnr\galaga_tn9k.fs` (see `docs/img/gowin-programmer-embflash.png`).

Notes from bring-up:
- The board boots from the **embedded** flash (`embFlash`, operations `5`/`6`). Writing external SPI flash (operations `8`–`15`) verifies but the board does not boot from it.
- Do not omit `--cable-index 4` — the default cable (`Gowin USB Cable(FT2CH)` at `2.5MHz`) failed embedded-flash writes.
- Do not pass `--uid FACTORYAIOT_PRO` to `programmer_cli.exe` — the BL702 FTDI UID reports as `null` (`USB Debugger A/0/<loc>/null`); select the cable with `--cable-index 4` (and optional non-zero `--location`).
- Use `MHz` suffix strings (`15MHz`, `10MHz`, `2.5MHz`) for `--frequency` in Gowin V1.9.12.04, not raw Hz integers (`15000000`).
- If `programmer` / `programmer_cli` reports `USB Debugger A/0/0/null` (`USB location:0`) and `Error: Cable failed to open via the channel.`, the onboard BL702 USB-JTAG bridge is wedged (`Win32Error=31`). Close the GUI, unplug the USB-C cable for ~3 s, replug (prefer a motherboard port over a hub), and confirm `--scan-cables F` shows a non-zero USB location.
- Set `PYTHONIOENCODING=utf-8` so `programmer_cli.exe` does not crash with a `surrogateescape` error.