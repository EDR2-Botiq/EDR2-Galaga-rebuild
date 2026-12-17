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

The [project requirements](docs/PRD.md) and the [project handbook](docs/handbook.md)
cover the FPGA game, electronics, cabinet restoration, community build and
public exhibit.

| | |
|---|---|
| Host | **EDR2-Botiq** — github.com/EDR2-Botiq ("EDR² — Eat, Drink, Repair and Repeat", Singapore) |
| Web / community | edr2.sg · facebook.com/edr2community |
| Releases | [Changelog](CHANGELOG.md) |
| Project lead | Tang Swee Seng ([@sweesengtang](https://github.com/sweesengtang)) |
| Support | Terence Ang ([@terenceang](https://github.com/terenceang)) |
| Contributors | [@the-observer07](https://github.com/the-observer07) · Victor Wee · Billy Tan |

## Carrier board

The 96 × 91 mm carrier connects a removable Tang Nano 9K to the cabinet’s keyed 40-pin control harness. The ribbon carries passive controls, ground and the optional speaker pair. The rocker is wired separately, and the external ESP32 reads NFC tags and pulses Grove J5 pin 1 once per accepted tap for Coin 1. The NFC design calls for an admin web UI to activate or deactivate tags. Only active tags earn credit. Two 8-position DIP switches set game options. Five plated M3 holes support the board, including one between the DIP banks.

The through-hole LM2596 supplies 5 V from the cabinet’s 12 V brick. Use HDMI audio for the first build. If the display cannot play audio, populate the onboard MAX98357A and connect one 4 Ω speaker across J4 pins 39 and 40. A socketable 24LC02B/P EEPROM is wired for high scores. The current firmware loses scores at power-off.

Budget about US$24 for fitted parts when reusing a Tang, plus PCB and shipping. [Build guide](docs/handbook.md#section-adapter-pcb) · [Parts budget](docs/handbook.md#section-budget) · [Carrier TODOs](docs/handbook.md#carrier-todos)

## Roadmap

| Phase | Goal | Status |
|-------|------|--------|
| 1. Identify the machine | Identify the cabinet, main board and stock panel | Complete |
| 2. Display | Select a standalone HDMI LCD monitor for video and audio | Complete |
| 3. FPGA core | Tang Nano 9K running at 720p60 with CRT filtering, HDMI audio and cabinet inputs. S2 audio fix verified on hardware. | Bench tested |
| 4. Carrier board | EasyEDA Pro schematic and PCB routed. Check power and connector orientation before ordering and bench testing. | In progress |
| 5. Cabinet integration | Mount monitor and carrier, connect the deck and check the assembly | Pending |
| 6. Public deployment | Endurance test, original artwork and handover | Pending |

## Getting started

| Task | Guide |
|---|---|
| Test the FPGA core | [Architecture and simulation](fpga/tn9k/README.md) |
| Build and program a board | [Gowin setup, flashing and verification](docs/programming.md) · [Game settings](docs/handbook.md#section-dip-switches) |
| Connect the controls | [Bench pin sheet](docs/handbook.md#section-pin-sheet) · [Original ribbon measurements](docs/handbook.md#section-controls-pinout) |
| Work on the carrier | [Schematic and connector schedule](docs/handbook.md#section-adapter-pcb) · [EasyEDA project](hardware/README.md) · [NFC proposal](docs/handbook.md#section-nfc-coin) |
| Identify the hardware | [Cabinet and arcade specs](docs/handbook.md#section-findings) · [Stock electronics](docs/handbook.md#section-original-hardware) · [Display](docs/handbook.md#section-display) |
| Find open work | [Roadmap](docs/handbook.md#section-roadmap) · [Project board](https://github.com/orgs/EDR2-Botiq/projects/1) · [Contributing](CONTRIBUTING.md) |
| Follow the rebuild | [Chronology](docs/handbook.md#section-chronology) · [Changelog](CHANGELOG.md) · [Sources](docs/handbook.md#section-references) |

The ROM-free tests need only PowerShell and Icarus Verilog. A board build
requires your own [ROM files](fpga/tn9k/ROMS/galaga/README.md). Keep ROMs
and bitstreams containing them out of the public repository.

## Repo layout

```
docs/            handbook, PRD, field records and datasheets
docs/datasheets/ panel datasheets
docs/img/        connector diagrams
hardware/        carrier board schematic and PCB layout (EasyEDA Pro + KiCad)
fpga/tn9k/       Tang Nano 9K Galaga core (see fpga/tn9k/README.md)
photos/          machine photos (build log evidence)
```

## Photo gallery

| | | |
|---|---|---|
| <img src="photos/control-panel-top.png" width="280" alt="Control panel"> | <img src="photos/stock-board-top-cropped.png" width="280" alt="Dead stock board"> | <img src="photos/panel-back-label.png" width="280" alt="Panel label"> |
| **Control panel** (2-way stick, FIRE, 2x start, 3-position volume, OFF/ON) | **Dead stock board** (being replaced by the 9K) | **Panel label** AUO M170ETN01.1 |
| <img src="photos/driver-board-kit.png" width="280" alt="HDMI driver board kit"> | <img src="photos/ribbon-connector-idc40.png" width="280" alt="40-pin IDC ribbon"> | <img src="photos/amp-pam8403-module.png" width="280" alt="PAM8403 amp module"> |
| **HDMI→LVDS driver board kit** *(superseded — kit not working; replaced by HDMI LCD monitor)* | **40-pin IDC deck ribbon** (feeds the new carrier board) | **PAM8403 amp module** *(unused while audio runs via HDMI)* |

Full set in `photos/`.

## Credits

- **Control pinout traced by Tang Swee Seng** ([@sweesengtang](https://github.com/sweesengtang)), Dec 2026 — first public documentation of the Arcade1Up Gen1 deck ribbon ([Cabinet ribbon trace](docs/handbook.md#section-controls-pinout))
- **Controls verified in game by Victor Wee and Billy Tan** (with Terence Ang), Dec 2026 — first bench play sessions on the actual machine: stick directions, FIRE and START 1P confirmed ([Control-to-FPGA mapping](docs/handbook.md#section-controls-pin-map), chronology 14c–14d)
- Machine photos: Tang Swee Seng, Terence Ang
- Original Galaga hardware facts: MAME project ([Sources and attributions](docs/handbook.md#section-references))
- Panel interface: AUO datasheet + community research ([Sources and attributions](docs/handbook.md#section-references))

## Trademark note

*Galaga* is a trademark of Bandai Namco Entertainment Inc.; *Arcade1Up* of
Arcade1Up GP LLC. This project only nominatively references the hardware the
team owns; it is not affiliated with or endorsed by either company. No
copyrighted game ROMs are distributed here.

## License

- Code & hardware design files: **MIT** — see `LICENSE`
- Docs & photos: **CC BY-SA 4.0** — see [Licensing](docs/handbook.md#section-licensing)
