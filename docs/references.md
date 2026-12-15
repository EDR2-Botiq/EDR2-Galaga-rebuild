# References & attributions

All external facts used in this repo, with sources. Accessed 2026-12-02.

## Project host

- **EDR2-Botiq** GitHub org — "EDR², Eat, Drink, Repair and Repeat",
  Singapore; https://github.com/EDR2-Botiq ; contact@edr2.sg
- Community: https://www.facebook.com/edr2community (org also lists the
  SGHomeDIY Facebook group and https://edr2.sg)
- Prior Tang Nano 9K repos in the org (useful for the FPGA core):
  - TN9K_HDMI (SystemVerilog): https://github.com/EDR2-Botiq/TN9K_HDMI
  - TN9K_Invaders (VHDL): https://github.com/EDR2-Botiq/TN9K_Invaders

## Original Namco Galaga (1981) hardware facts

- **MAME driver source `galaga.cpp`** (MAME project, BSD-3-Clause;
  copyright-holders Nicola Salmoria et al.)
  https://github.com/mamedev/mame/blob/master/src/mame/namco/galaga.cpp
  Supports: 3x Z80 @ 3.072 MHz (18.432 MHz master / 6), pixel clock 6.144 MHz
  (master / 3), raster 288x224 (rotated in cab), vsync 60.606060 Hz, Namco
  customs 06xx/07xx/08xx/51xx/54xx + video 00xx/02xx/04xx/05xx, 3-voice WSG,
  inputs (2-way stick, 1 fire, 1P/2P start, coin, service).
  Also the source for the DIP switch setting tables (INPUT_PORTS_START(galaga),
  DSWA/DSWB blocks with PORT_DIPLOCATION) used in `docs/dip-switches.md`.

## Display / panel

- **AUO M170ETN01.1 Product Specification** (PDF, 32 pp., AU Optronics)
  — committed at `docs/datasheets/M170ETN01.1.pdf`. Copyright AUO; included
  as reference documentation for this rebuild. Local copy mirror sources:
  beyondinfinite.com / displaysell.com / miqidisplay.com datasheet libraries.
  Supports: 1280x1024 SXGA, dual-channel LVDS (6-bit + Hi-FRC), 30-pin 1.0 mm
  connector, 5.0 V panel power, WLED backlight on separate 6-pin connector,
  no integrated backlight driver.
- **auo-lcd.com product record (Hangzhou Xuhong)** — corroborates interface,
  connector, WLED, dimensions:
  https://www.auo-lcd.com/products/auo-lcd-screen/17inch/m170etn01.1.html

## Sipeed / Gowin FPGA boards

- **Sipeed wiki — Tang Nano 9K** (GW1NR-LV9QN88, 2x24P headers, onboard
  HDMI/BL702 USB-JTAG+UART, 2 buttons, 6 LEDs, "avoid JTAG/MODE/DONE pins")
  https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html
- **Sipeed wiki — Tang series overview** (Nano/Primer/Mega lineup, specs)
  https://wiki.sipeed.com/hardware/en/tang/
- **Sipeed wiki — Tang Primer 25K** (GW5A-LV25MG121; dock "exposes all pins
  excluding MIPI high-speed pins")
  https://wiki.sipeed.com/hardware/en/tang/tang-primer-25k/primer-25k.html
- Official pin-assignment work must use Sipeed's 9K bit-map + schematic:
  https://dl.sipeed.com/shareURL/TANG/Nano%209K/

### Tang Nano 9K direct download links (also cached locally in docs/tang-nano-9k/, gitignored)

Board documents:

| Doc | Link |
|-----|------|
| Schematic rev 3674 | https://dl.sipeed.com/fileList/TANG/Nano%209K/2_Schematic/Tang_nano_9K_3674_schematics.pdf |
| Schematic rev 3672 | https://dl.sipeed.com/fileList/TANG/Nano%209K/2_Schematic/Tang_Nano_9k_3672_Schematic.pdf |
| Board datasheet (EN) | https://dl.sipeed.com/fileList/TANG/Nano%209K/1_Specification/Sipeed_Tang_nano_9K_Datasheet_ENV1.0.pdf |
| Top designator drawing | https://dl.sipeed.com/fileList/TANG/Nano%209K/3_Bit_number_map/Tang_Nano_9K_3672_Top_Designator_Drawing.pdf |
| Bottom designator drawing | https://dl.sipeed.com/fileList/TANG/Nano%209K/3_Bit_number_map/Tang_Nano_9K_3672_Bot_Designator_Drawing.pdf |
| Interactive BOM (rev 3672) | https://dl.sipeed.com/fileList/TANG/Nano%209K/3_Bit_number_map/Tang_Nano_9K_3672_ibom.html |
| Dimensions (PDF / DXF / DWG) | https://dl.sipeed.com/fileList/TANG/Nano%209K/4_Dimensional_drawing/Tang_Nano_9K_3672_size.pdf |

Chip manuals (Gowin GW1NR-9):

| Doc | Link |
|-----|------|
| GW1NR-9 pinout (PDF) | https://dl.sipeed.com/fileList/TANG/Nano%209K/6_Chip_Manual/EN/UG803-1.6E_GW1NR-9%20Pinout.pdf |
| GW1NR-9 pinout (XLSX) | https://dl.sipeed.com/fileList/TANG/Nano%209K/6_Chip_Manual/EN/UG803-1.6E_GW1NR-9%20Pinout.xlsx |
| GW1NR series datasheet (DS117) | https://dl.sipeed.com/fileList/TANG/Nano%209K/6_Chip_Manual/EN/DS117-2.9.3E_GW1NR%20series%20of%20%20FPGA%20Products%20DataSheet.pdf |
| Package & pinout (UG119) | https://dl.sipeed.com/fileList/TANG/Nano%209K/6_Chip_Manual/EN/UG119-1.6E_GW1NR%20series%20of%20FPGA%20Products%20Package%20and%20Pinout.pdf |
| Schematic manual (UG284) | https://dl.sipeed.com/fileList/TANG/Nano%209K/6_Chip_Manual/EN/UG284-1.8E_GW1NR%20Series%20of%20FPGA%20Products%20Schematic%20Manual.pdf |
| Gowin software user guide (SUG100) | https://dl.sipeed.com/fileList/TANG/Nano%209K/6_Chip_Manual/EN/General%20Guide/SUG100-2.6E_Gowin%20Software%20User%20Guide.pdf |
| Clock user guide (UG286) | https://dl.sipeed.com/fileList/TANG/Nano%209K/6_Chip_Manual/EN/General%20Guide/UG286-1.9.1E_Gowin%20Clock%20User%20Guide.pdf |
| GPIO user guide (UG289) | https://dl.sipeed.com/fileList/TANG/Nano%209K/6_Chip_Manual/EN/General%20Guide/UG289-1.9.2E_Gowin%20Programmable%20IO%20_GPIO_%20User%20Guide.pdf |
| All EN manuals bundled | https://dl.sipeed.com/fileList/TANG/Nano%209K/6_Chip_Manual/EN/General%20Guide/PackAll-en.tar.gz |

Note: two PCB revisions exist (3672 vs 3674) — check the board's silkscreen
when the 9K arrives and use the matching schematic/designator set.

## Arcade1Up Gen1 Galaga (community research)

- **r/Arcade1Up** threads: stock joystick = 2x 4-pin plugs (8 wires, keep
  direction pairs), buttons 2-pin:
  https://www.reddit.com/r/Arcade1Up/comments/9vxfxv/
  https://www.reddit.com/r/Arcade1Up/comments/9rqzgw/
  https://www.reddit.com/r/Arcade1Up/comments/9zazdu/
- **DIY Retro Arcade / DIY Arcade** — Galaga LED control-deck kits
  (3 LED buttons, 12 V splitter, 12 V→5 V board — confirms deck rails):
  https://www.diyretroarcade.com/products/led-control-deck-upgrade-kit-compatible-with-galaga-arcade1up
- **Volume pot mod thread** — speaker wires run through deck (yellow pair):
  https://www.reddit.com/r/Arcade1Up/comments/bql6u8/
- **WorthPoint listing** — "Galaga Control Deck & PCB" is a replaceable
  Gen1 part (incl. ribbon): separate deck PCB from main board.
- **Arcade1Up support (Zendesk)** — official service procedure is literally
  "trace the wires" from switch to board; no published pinout:
  https://dynanetos.zendesk.com/hc/en-us/articles/360048821293
- **BILT** — official Arcade1Up interactive assembly instructions
  (Galaga/Galaxian cab): https://bilt.ai/instructions/arcade1up/

## Component facts (design references)

- TI **LM2596** simple buck regulator datasheet (3 A class, 150 kHz)
- TI **PCM5102** I2S DAC datasheet (integrated PLL — no MCLK needed)
- Diodes Inc. **PAM8403** 5 V class-D 2x3 W datasheet
- SS34 = 40 V / 3 A Schottky (generic; any equivalent)

## Search notes

- No public pinout found for the Arcade1Up Gen1 main-board 40-pin deck
  ribbon (searched via DuckDuckGo, 2026-12-02; modders bypass it with USB
  encoders rather than document it). See the [measured pinout](controls-pinout.md).
- panelook.com was unreachable (captcha) — not used as a source.

## Trademarks

- *Galaga* is a trademark of Bandai Namco Entertainment Inc. This project is
  not affiliated with, endorsed by, or sponsored by Bandai Namco.
- *Arcade1Up* is a trademark of Arcade1Up GP LLC / Tastemakers LLC.
  References are nominative (identifying the hardware being rebuilt).
- We rebuild hardware the team owns; no copyrighted game ROMs are distributed
  in this repository.
