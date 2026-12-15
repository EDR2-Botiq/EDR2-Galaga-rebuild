# EDR2 Galaga Rebuild

Rebuild of a dead Galaga arcade machine for public display and use. The original
electronic core is replaced with a **Tang Nano 9K** FPGA board driving **HDMI**.

<p align="center">
  <img src="photos/cabinet-front-full.png" alt="The machine — Arcade1Up Galaga/Galaxian cabinet" width="420">
</p>

> **This is a community build.** Members of the public — beginners welcome —
> work together to bring the machine back to life, learning electronics, FPGA
> development, PCB design, woodwork and design along the way. Everything is
> documented here so anyone can follow along, contribute, or rebuild one
> themselves. Hosted by **EDR² — Eat, Drink, Repair and Repeat** (Singapore).

The project covers two workstreams:

- **Electronics rebuild** — FPGA core (CPU, video, sound, I/O) on a Tang Nano 9K with HDMI output
- **Cabinet modifications** — monitor mounting, control panel, power, and cosmetic restoration

## Project

| | |
|---|---|
| Host | **EDR2-Botiq** — github.com/EDR2-Botiq ("EDR² — Eat, Drink, Repair and Repeat", Singapore) |
| Web / community | edr2.sg · facebook.com/edr2community |
| Version | **v0.1.0** (docs milestone — see CHANGELOG.md) |
| Project lead | Tang Swee Seng ([@sweesengtang](https://github.com/sweesengtang)) |
| Support | Terence Ang ([@terenceang](https://github.com/terenceang)) |
| Contributors | [@the-observer07](https://github.com/the-observer07) · Victor Wee · Billy Tan · new members welcome — see Contributing below |

Contributor access is managed by the project lead. All work goes through pull
requests reviewed by the lead or support.

**Contributors wanted:** PCB designer (EasyEDA), FPGA/Verilog, electronics,
woodwork, artist (original artwork only). **No experience needed to join the
learning track** — experienced members mentor newcomers. To join, email
**contact@edr2.sg** with your GitHub username and skill (or "beginner") —
see `CONTRIBUTING.md`.

Note: the org already hosts `TN9K_HDMI` (SystemVerilog) and `TN9K_Invaders`
(VHDL) — working Tang Nano 9K HDMI output examples we can build on.

## Roadmap

| Phase | Goal | Status |
|-------|------|--------|
| 1. Identify the machine | Cabinet type, manufacturer, board set, ROM set | **Done — Arcade1Up Galaga cabinet, 2018 (see docs/findings.md)** |
| 2. Display | Switched from non-working AUO M170ETN01.1 LVDS driver board to a standalone **HDMI LCD monitor** (video + HDMI audio) | **Done (docs/display.md)** |
| 3. FPGA core | Tang Nano 9K: 3x Z80, video, Namco customs (06xx/51xx/54xx, 05xx starfield, WSG), and HDMI with 48 kHz audio. The `720p` branch targets 1280×720 at 60 Hz. The earlier 480p prototype was verified in SRAM and embedded flash. | In progress |
| 4. Carrier board | EasyEDA design, JLCPCB fab, trace + assemble | Pending |
| 5. Cabinet integration | Mounting, wiring, controls, audio, safety review | Pending |
| 6. Public deployment | Endurance test, artwork, signage, maintenance guide | Pending |

Full breakdown with acceptance criteria: **`docs/roadmap.md`**

Note: this is an Arcade1Up replica, so there is no original Namco board to
dump. The core will load game ROMs from files provided by the user (ROMs are
not distributed in this public repo).

## Reference specs — original Namco Galaga (1981)

- CPU: **3x Z80 @ 3.072 MHz** (main + motion sub-CPU + sound), XTAL 18.432 MHz
- Video: raster 288x224 native (rotated 90 deg in cabinet = 224x288 portrait), 60.606 Hz, pixel clock 6.144 MHz
- Monitor: 19" 15.7 kHz RGB CRT in upright cabinet (13" in cabaret versions)
- Namco customs: 06xx (bus interface), 07xx (clock divider), 08xx (bus controller), 51xx (I/O MCU), 54xx (explosion sound); video board: 02xx, 04xx, 05xx (starfield); 3-voice WSG (sound)
- Controls: 2-way joystick (left/right) + fire button + start button

Source: MAME driver `galaga.cpp` — see `docs/references.md` for all attributions.

## Repo layout

```
docs/            design notes: machine ID, display, carrier board, pinouts
docs/datasheets/ panel datasheets
docs/img/        connector diagrams
docs/references.md   sources & attributions
docs/chronology.md   build timeline
photos/          machine photos (build log evidence)
hardware/        carrier board (EasyEDA design files, Gerbers) — phase 4
fpga/tn9k/        Tang Nano 9K Galaga core (phase 3; see fpga/tn9k/README.md)
```

## Getting started

1. Machine and display identified — see `docs/findings.md` and `docs/display.md`.
2. Current actions: control trace session (`docs/controls-trace-form.md`),
   HDMI LCD monitor integration (`docs/display.md`), power brick label photo.
3. Carrier board design: `docs/adapter-pcb.md`. FPGA build & flashing: `docs/programming.md`. Original hardware notes:
   `docs/original-hardware.md`. Build timeline: `docs/chronology.md`.
4. Project tracking: **github.com/orgs/EDR2-Botiq/projects/1** ("Galaga
   rebuild") — setup reference in `docs/project-board.md`.

## Photo gallery

| | | |
|---|---|---|
| <img src="photos/control-panel-top.png" width="280" alt="Control panel"> | <img src="photos/stock-board-top-cropped.png" width="280" alt="Dead stock board"> | <img src="photos/panel-back-label.png" width="280" alt="Panel label"> |
| **Control panel** (2-way stick, FIRE, 2x start, VOL±, OFF/ON) | **Dead stock board** (being replaced by the 9K) | **Panel label** AUO M170ETN01.1 |
| <img src="photos/driver-board-kit.png" width="280" alt="HDMI driver board kit"> | <img src="photos/ribbon-connector-idc40.png" width="280" alt="40-pin IDC ribbon"> | <img src="photos/amp-pam8403-module.png" width="280" alt="PAM8403 amp module"> |
| **HDMI→LVDS driver board kit** *(superseded — kit not working; replaced by HDMI LCD monitor)* | **40-pin IDC deck ribbon** (feeds the new carrier board) | **PAM8403 amp module** *(unused while audio runs via HDMI)* |

Full set in `photos/`.

## Credits

- **Control pinout traced by Tang Swee Seng** ([@sweesengtang](https://github.com/sweesengtang)), Dec 2026 — first public documentation of the Arcade1Up Gen1 deck ribbon (`docs/controls-pinout.md`)
- **Controls verified in game by Victor Wee and Billy Tan** (with Terence Ang), Dec 2026 — first bench play sessions on the actual machine: stick directions, FIRE and START 1P confirmed (`docs/controls-pin-map.md`, chronology 14c–14d)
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
