# TN9K-Galaga

Standalone Tang Nano 9K prototype of the Galaga core (integrated from the former TN9K-Galaga repo; independent of the carrier board work). Full Namco **Galaga** arcade hardware port for the **Sipeed Tang Nano 9K** (`GW1NR-LV9QN88PC6/I5`), ported from `ACG525 Galaga`.

## Architecture

- **Core (`rtl/galaga_core.sv`)** combines three Z80s, Namco 06xx/51xx I/O, a three-voice WSG and a tilemap, sprite and starfield renderer. The 54xx sound processor runs `54xx.bin` on the MB8844. Its three bandpass filters share one arithmetic datapath. They sample all DACs together, process one channel per clock and finish before the next mixer update.
- **Frame-locked line buffer (`rtl/galaga_linebuffer.sv`)** stores 16 rows in three BSRAM banks covering columns 0–127, 128–255 and 256–287. The core runs for 101,376 video clocks (6.08256 MHz) per 1,237,500 HDMI pixel clocks. Starting the core at HDMI line 20 keeps writes ahead of the 3× viewport throughout each frame.
- **CRT filter (`boards/tn9k/crt_filter.sv`)** uses three `MULT9X9` multipliers, one per RGB channel. The first two rows of each 3× pixel use `BRIGHT_GAIN` (230/256) and the third uses `DARK_GAIN` (140/256). A soft glow adds 1/16 of each horizontal neighbor and 1/32 of each pixel two positions away. The first and third rows also pick up 1/16 of the source row above and below respectively. These reads reuse the line buffer. Each channel saturates at 255 and the margins stay black.
- **HDMI output (`boards/tn9k/tn9k_hdmi_output.sv`)** targets 1280×720 at 60 Hz (CTA VIC 4) with a 3× rotated viewport (864×672, starting at `(208, 24)`) and 48 kHz 16-bit stereo PCM. The `rPLL` generates 371.25 MHz for `OSER10` and `CLKDIV /5` supplies the 74.25 MHz pixel clock. This is 742.5 Mb/s per TMDS lane. Gowin lists 650 Mb/s as the stable DVI rate for the C6/I5 speed grade, so monitor compatibility requires a bench check. [Gowin DVI TX/RX guide](https://www.gowinsemi.com/upload/database_doc/2720/document/69cab0e35c660.pdf#page=22)
- **Controls** use active-low inputs. S1 resets the game. S2 inserts a coin and requests a one-player start. An NFC pulse adds coins only. See the [pin sheet](../../docs/pin-sheet.md) for active and reserved inputs and [game settings](../../docs/dip-switches.md) for coinage and free play.

## Build and program

Follow the [programming guide](../../docs/programming.md) for the ROM list,
Gowin build, USB scan, SRAM or embedded flash selection and board checks.
The [board constraints](boards/tn9k/galaga.cst) define package pins.

## Resource Utilization (`GW1NR-LV9QN88PC6/I5`)

Gowin EDA `V1.9.12.04` reported the following utilization for the 720p60 CRT build with the S2 fix on 2026-12-16.

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Logic (LUT/ALU/SSRAM) | 7,633 | 8,640 | 89% |
| Registers | 2,512 | 6,693 | 38% |
| CLS | 4,080 | 4,320 | 95% |
| BSRAM (18 Kb) | 25 | 26 | 97% |
| DSP | 4.5 | 10 | 45% |
| rPLL | 1 | 2 | 50% |

Gowin reports **0 setup violations and 0 hold violations**, with a pixel-clock Fmax of 87.484 MHz against the 74.25 MHz target.

## Simulation

Run these commands from the repository root in PowerShell with `iverilog`
and `vvp` on PATH. The first command runs all four ROM-free checks.

```powershell
.\fpga\tn9k\tools\Test-Galaga.ps1
.\fpga\tn9k\tools\Test-Galaga.ps1 -Suite Boot
.\fpga\tn9k\tools\Test-Galaga.ps1 -Suite Full
```

| Suite | Inputs | Checks |
|---|---|---|
| Unit (default) | None | CPU arbitration and interrupts, credit reporting, DAC and mixer timing, CRT gain, glow and viewport alignment |
| Boot | Main, motion and sound ROMs | Early tile RAM traffic and watchdog. A longer run checks secondary CPU checksums at the first 06xx transfer. |
| Full | [All 14 files](ROMS/galaga/README.md) | Integrated core, watchdog and video output, including unknown pixel detection |

Boot and Full default to 12 frames. Use `-Frames` for a longer run and
`-RomDirectory` for a different ROM folder. A short run exercises startup
only. The boot test reports whether it reached the checksum checkpoint.
Generated files stay under `fpga/tn9k/build/sim/`.

For standalone hex conversion use `tools/Prepare-GalagaRoms.ps1` with
`-OutputDirectory`. Add `-ProgramOnly` for just the three CPU images.
For custom CPU dumps pass `-Main` (one 16 KiB file or four ordered 4 KiB
files), `-Motion` and `-Sound` instead of a ROM directory.

### Credit and audio regression tests

**S2 during play** adds one credit and plays one chime at default coinage.
The fix was confirmed on the Tang Nano 9K on 2026-12-16 after programming
and verifying embedded flash. See the [post-flash check](../../docs/programming.md#4-post-flash-hardware-verification).

S2 inserts a coin and pulses START 1P 150 ms later. The ROM detects a start
when the credit balance drops. The old 51xx logic briefly returned `0xA1`
for START 1P, which the ROM interpreted as a credit increase. In simulation
the sound queue grew from 1 to 65 chimes. A new game cleared the queue, but
during play it took about 35 seconds to drain.

[`galaga_io_06xx.sv`](rtl/galaga_io_06xx.sv) now reports the balance after
deducting a credit. It accepts coins throughout play and ignores further
starts until the ROM sends 51xx command 2 again. ROM simulation confirmed
that the saved credit could start a second game after game over.

The Unit suite includes [the credit test](sim/galaga_credits_tb.sv)
and [the audio test](sim/galaga_audio_tb.sv). The credit test checks the
first byte after START, repeated starts during play, rearming and free play.
The audio test checks simultaneous DAC capture, filter history and PCM timing.
