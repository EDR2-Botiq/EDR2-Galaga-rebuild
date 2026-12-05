# TN9K-Galaga

Standalone Tang Nano 9K prototype of the Galaga core (integrated from the former TN9K-Galaga repo; independent of the carrier board work). Full Namco **Galaga** arcade hardware port for the **Sipeed Tang Nano 9K** (`GW1NR-LV9QN88PC6/I5`), ported from `ACG525 Galaga`.

## Architecture

- **Core (`rtl/galaga_core.sv`)**: Triple-Z80 CPU board (`galaga_cpu_board`), Namco 06xx/51xx/54xx custom I/O & SFX (`galaga_io_06xx`), 3-channel WSG + DSP IIR audio (`galaga_sound`), and tilemap/64-sprite/starfield video renderer (`galaga_video`).
- **Frame-Locked 4-Line Ring Buffer (`rtl/galaga_linebuffer.sv`)**: Replaces the ACG525's 28-BSRAM full framebuffer (which exceeds the GW1NR-9's 26 BSRAM blocks) with a single-BSRAM (2048 × 7-bit) 4-line ring buffer. A Bresenham NCO generates `video_clk` (`512/2275 × 27 MHz = 6.0765 MHz`, `cpu_clk = 3.0382 MHz`) locked to the exact 720×480p59.94 HDMI frame rate (`384 × 264 = 101,376` video clocks per `858 × 525 = 450,450` HDMI pixel clocks) and released at HDMI line `y = 14`, keeping writes 1.0–2.3 lines ahead of HDMI reads with zero tearing or drift.
- **HDMI Output (`boards/tn9k/tn9k_hdmi_output.sv`)**: 720×480p59.94 (CTA VIC 2, 4:3) with 2× rotated viewport (576×448 centered at `(72, 16)`), 50% CRT scanlines, and 48 kHz 16-bit stereo PCM HDMI audio via a single `rPLL` (27 MHz → 135 MHz), `CLKDIV /5`, `OSER10`, and `ELVDS_OBUF`.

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

Connect each normally open joystick or button switch between its GPIO and board `GND`. The controller inputs are active-low 3.3 V GPIOs with internal pull-ups and use the LCD connector nets. The pin numbers in this table are FPGA package pins.

| Signal | Pin | Bank / IO | Function |
|---|---:|---|---|
| `clk` | 52 | 3.3V | 27 MHz onboard oscillator |
| `btn_s1_n` | 4 | 1.8V | Onboard **S1** — Auto Insert Coin + Start 1P |
| `btn_s2_n` | 3 | 1.8V | Onboard **S2** — Soft Reset Galaga core |
| `joy_n[0]` | 48 | 3.3V | External **Left** (SPI LCD P2 pin 8, CS) |
| `joy_n[1]` | 49 | 3.3V | External **Right** (SPI LCD P2 pin 4, RS) |
| `joy_n[2]` | 31 | 3.3V | External **Fire** (RGB LCD J4 pin 38, YD) |
| `joy_n[3]` | 32 | 3.3V | External **Start 1P** (RGB LCD J4 pin 37, XR) |
| `joy_n[4]` | 50 | 3.3V | External **Coin 1** (RGB LCD J4 pin 40, YU) |
| `led_n[0..5]` | 10, 11, 13, 14, 15, 16 | 1.8V | Active-low LEDs: PLL Lock, Left, Right, Fire, Coin/Start, Heartbeat |
| `hdmi_clk_p/n` | 69 / 68 | 3.3V | HDMI TMDS Clock |
| `hdmi_data_p/n[0]` | 71 / 70 | 3.3V | HDMI TMDS Data 0 |
| `hdmi_data_p/n[1]` | 73 / 72 | 3.3V | HDMI TMDS Data 1 |
| `hdmi_data_p/n[2]` | 75 / 74 | 3.3V | HDMI TMDS Data 2 |

## Build & Flash

Build the bitstream (converts ROMs from `ROMS/galaga` and runs Gowin synthesis + P&R):

```powershell
.\boards\tn9k\Build-Galaga.ps1
```

Output bitstream: `build\galaga_tn9k\impl\pnr\galaga_tn9k.fs`

Program Tang Nano 9K SRAM (volatile) or internal Flash:

```powershell
# SRAM (fast test)
& 'C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe' --device GW1NR-9C --operation_index 2 --fsFile 'build\galaga_tn9k\impl\pnr\galaga_tn9k.fs'

# External SPI Flash (persistent, bscan)
& 'C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe' --device GW1NR-9C --operation_index 13 --fsFile 'build\galaga_tn9k\impl\pnr\galaga_tn9k.fs'

# Internal Flash (persistent)
& 'C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe' --device GW1NR-9C --operation_index 6 --fsFile 'build\galaga_tn9k\impl\pnr\galaga_tn9k.fs'
```

## ROMs

Not included. Copy your own Galaga ROM set into `ROMS/galaga/` (git-ignored) before building.

## Provenance / licensing

RTL was ported from the ACG525 Galaga project; `rtl/third_party/hdmi` is MIT (see its `LICENSE-MIT`). Confirm the upstream license of the ported core before redistributing.
