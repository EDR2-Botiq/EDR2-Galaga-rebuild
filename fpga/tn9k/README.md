# TN9K-Galaga

Standalone Tang Nano 9K prototype of the Galaga core (integrated from the former TN9K-Galaga repo; independent of the carrier board work). Full Namco **Galaga** arcade hardware port for the **Sipeed Tang Nano 9K** (`GW1NR-LV9QN88PC6/I5`), ported from `ACG525 Galaga`.

## Architecture

- **Core (`rtl/galaga_core.sv`)** combines three Z80s, Namco 06xx/51xx I/O, a three-voice WSG and a tilemap, sprite and starfield renderer. The 54xx sound processor runs `54xx.bin` on the MB8844. Its three bandpass filters share one arithmetic datapath. They sample all DACs together, process one channel per clock and finish before the next mixer update.
- **Frame-locked line buffer (`rtl/galaga_linebuffer.sv`)** stores 16 rows in three BSRAM banks covering columns 0–127, 128–255 and 256–287. The core runs for 101,376 video clocks (6.08256 MHz) per 1,237,500 HDMI pixel clocks. Starting the core at HDMI line 20 keeps writes ahead of the 3× viewport throughout each frame.
- **CRT filter (`boards/tn9k/crt_filter.sv`)** uses three `MULT9X9` multipliers, one per RGB channel. The first two rows of each 3× pixel use `BRIGHT_GAIN` (230/256) and the third uses `DARK_GAIN` (140/256). A soft glow adds 1/16 of each horizontal neighbor and 1/32 of each pixel two positions away. The first and third rows also pick up 1/16 of the source row above and below respectively. These reads reuse the line buffer. Each channel saturates at 255 and the margins stay black.
- **HDMI output (`boards/tn9k/tn9k_hdmi_output.sv`)** targets 1280×720 at 60 Hz (CTA VIC 4) with a 3× rotated viewport (864×672, starting at `(208, 24)`) and 48 kHz 16-bit stereo PCM. The `rPLL` generates 371.25 MHz for `OSER10` and `CLKDIV /5` supplies the 74.25 MHz pixel clock. This is 742.5 Mb/s per TMDS lane. Gowin lists 650 Mb/s as the stable DVI rate for the C6/I5 speed grade, so monitor compatibility requires a bench check. [Gowin DVI TX/RX guide](https://www.gowinsemi.com/upload/database_doc/2720/document/69cab0e35c660.pdf#page=22)
- **Controls & cabinet I/O (top-level)**: debounced active-low inputs (L/R/fire, START 1P, coin, NFC tap pulse), onboard S2 = auto coin+start / S1 = soft reset. Physical DIP banks, 3-position VOL switch, and START 2P are **currently disabled** (pins reserved): the RTL hardwires factory defaults (**1 coin 1 play**, `dip_b = 8'h97`, `dip_a = 8'hF4`; set `dip_b_l = 8'h90` for Free Play) and MEDIUM volume; audio rides the HDMI stream directly (48 kHz stereo PCM to the HDMI LCD monitor; no I2S output).

## Resource Utilization (`GW1NR-LV9QN88PC6/I5`)

Gowin EDA `V1.9.12.04` reported the following utilization for 720p60 with the CRT filter on 2026-12-16.

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Logic (LUT/ALU/SSRAM) | 7,645 | 8,640 | 89% |
| Registers | 2,511 | 6,693 | 38% |
| CLS | 4,085 | 4,320 | 95% |
| BSRAM (18 Kb) | 25 | 26 | 97% |
| DSP | 4.5 | 10 | 45% |
| rPLL | 1 | 2 | 50% |

Gowin reports **0 setup violations and 0 hold violations**, with a pixel-clock Fmax of 90.733 MHz against the 74.25 MHz target. Physical HDMI output remains unverified.

### CRT regression test

From `fpga/tn9k`, run this ROM-free Icarus Verilog test to compare the filtered output with a reference pattern across the viewport and its borders.

```powershell
New-Item -ItemType Directory -Force build | Out-Null
iverilog -g2012 -s crt_filter_tb -o build/crt_filter_tb.vvp boards/tn9k/rotated_viewport.sv boards/tn9k/crt_filter.sv sim/crt_filter_tb.sv
vvp build/crt_filter_tb.vvp
```

### Audio regression test

From `fpga/tn9k`, run this ROM-free check with Icarus Verilog to verify that all three DACs sample together and the shared filters finish before the mixer reads them.

```powershell
New-Item -ItemType Directory -Force build | Out-Null
iverilog -g2012 -s galaga_audio_tb -o build/galaga_audio_tb.vvp -f rtl/galaga_core.f sim/galaga_audio_tb.sv
vvp build/galaga_audio_tb.vvp
```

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
(`btn_start2_n` 33, `vol_a_n`/`vol_b_n` 34/35, and DIP banks)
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
