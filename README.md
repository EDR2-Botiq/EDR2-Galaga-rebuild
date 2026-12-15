# EDR2 Galaga Rebuild

We’re rebuilding a 2018 Arcade1Up cabinet for public play. A **Tang Nano 9K**
replaces the failed game board and sends 720p60 video and audio over HDMI.
The FPGA prototype is playable. The next step is to finish the carrier board
and mount the monitor.

<p align="center">
  <img src="photos/cabinet-front-full.png" alt="The machine — Arcade1Up Galaga/Galaxian cabinet" width="420">
</p>

**EDR² — Eat, Drink, Repair and Repeat** hosts this community build in
Singapore. Beginners are welcome to learn FPGA development, electronics,
PCB design, woodwork or original artwork with a mentor.
[How to join](CONTRIBUTING.md#contributors-wanted)

## Project

| | |
|---|---|
| Host | **EDR2-Botiq** — github.com/EDR2-Botiq ("EDR² — Eat, Drink, Repair and Repeat", Singapore) |
| Web / community | edr2.sg · facebook.com/edr2community |
| Releases | [Changelog](CHANGELOG.md) |
| Project lead | Tang Swee Seng ([@sweesengtang](https://github.com/sweesengtang)) |
| Support | Terence Ang ([@terenceang](https://github.com/terenceang)) |
| Contributors | [@the-observer07](https://github.com/the-observer07) · Victor Wee · Billy Tan |

## Roadmap

| Phase | Goal | Status |
|-------|------|--------|
| 1. Identify the machine | Identify the cabinet, main board and stock panel | Complete |
| 2. Display | Select a standalone HDMI LCD monitor for video and audio | Complete |
| 3. FPGA core | Tang Nano 9K running at 720p60 with CRT filtering, HDMI audio and cabinet inputs. S2 audio fix verified on hardware. | Bench tested |
| 4. Carrier board | EasyEDA schematic captured. Check power and connector orientation before layout and fabrication. | In progress |
| 5. Cabinet integration | Mount monitor and carrier, connect the deck and check the assembly | Pending |
| 6. Public deployment | Endurance test, original artwork and handover | Pending |

## Getting started

| Task | Guide |
|---|---|
| Test the FPGA core | [Architecture and simulation](fpga/tn9k/README.md) |
| Build and program a board | [Gowin setup, flashing and verification](docs/programming.md) · [Game settings](docs/dip-switches.md) |
| Connect the controls | [Bench pin sheet](docs/pin-sheet.md) · [Original ribbon measurements](docs/controls-pinout.md) |
| Work on the carrier | [Schematic and connector schedule](docs/adapter-pcb.md) · [EasyEDA project](hardware/README.md) · [NFC proposal](docs/nfc-coin.md) |
| Identify the hardware | [Cabinet and arcade specs](docs/findings.md) · [Stock electronics](docs/original-hardware.md) · [Display](docs/display.md) |
| Find open work | [Roadmap](docs/roadmap.md) · [Project board](https://github.com/orgs/EDR2-Botiq/projects/1) · [Contributing](CONTRIBUTING.md) |
| Follow the rebuild | [Chronology](docs/chronology.md) · [Changelog](CHANGELOG.md) · [Sources](docs/references.md) |

The ROM-free tests need only PowerShell and Icarus Verilog. A board build
requires your own [ROM files](fpga/tn9k/ROMS/galaga/README.md). Keep ROMs
and bitstreams containing them out of the public repository.

## Photo gallery

| | | |
|---|---|---|
| <img src="photos/control-panel-top.png" width="280" alt="Control panel"> | <img src="photos/stock-board-top-cropped.png" width="280" alt="Dead stock board"> | <img src="photos/panel-back-label.png" width="280" alt="Panel label"> |
| **Control panel** (2-way stick, FIRE, 2x start, 3-position volume, OFF/ON) | **Dead stock board** (being replaced by the 9K) | **Panel label** AUO M170ETN01.1 |
| <img src="photos/driver-board-kit.png" width="280" alt="HDMI driver board kit"> | <img src="photos/ribbon-connector-idc40.png" width="280" alt="40-pin IDC ribbon"> | <img src="photos/amp-pam8403-module.png" width="280" alt="PAM8403 amp module"> |
| **HDMI→LVDS driver board kit** *(superseded — kit not working; replaced by HDMI LCD monitor)* | **40-pin IDC deck ribbon** (feeds the new carrier board) | **PAM8403 amp module** *(unused while audio runs via HDMI)* |

Full set in `photos/`.

## Credits

- **Control pinout traced by Tang Swee Seng** ([@sweesengtang](https://github.com/sweesengtang)), Dec 2026 — first public documentation of the Arcade1Up Gen1 deck ribbon (`docs/controls-pinout.md`)
- **Controls verified in game by Victor Wee and Billy Tan** (with Terence Ang), Dec 2026 — first bench play sessions on the actual machine: stick directions, FIRE and START 1P confirmed (`docs/pin-sheet.md`, chronology 14c–14d)
- Machine photos: Tang Swee Seng, Terence Ang
- Original Galaga hardware facts: MAME project (`docs/references.md`)
- Panel interface: AUO datasheet + community research (`docs/references.md`)

## Trademark note

*Galaga* is a trademark of Bandai Namco Entertainment Inc.; *Arcade1Up* of
Arcade1Up GP LLC. This project only nominatively references the hardware the
team owns; it is not affiliated with or endorsed by either company. No
copyrighted game ROMs are distributed here.

## License

- Code & hardware design files (when added): **MIT** — see `LICENSE`
- Docs & photos: **CC BY-SA 4.0** — see `docs/licensing.md`
