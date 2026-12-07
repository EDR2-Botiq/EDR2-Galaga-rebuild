# Changelog

Format: [semver](https://semver.org/) adapted for a hardware+docs project —
major = core working / cabinet playable, minor = milestone completed,
patch = doc/fix corrections. Dates are UTC.

## [v0.1.0] — 2026-12-02

Documentation milestone: machine identified, display identified, carrier
board concept locked, trace session packaged.

### Added
- Machine ID: Arcade1Up Galaga cabinet, 2018 (`docs/findings.md`)
- Display: AUO M170ETN01.1 17" 1280x1024, dual-channel LVDS; datasheet in
  `docs/datasheets/` (`docs/display.md`)
- Driver-board (HDMI->LVDS) assessment and bench-test plan (`docs/display.md`)
- Carrier board concept: 9K footprint, 40-pin IDC, power tree (LM2596-5.0),
  audio chain (I2S -> PCM5102 -> pot -> PAM8403), 9K pin budget
  (`docs/adapter-pcb.md`)
- Control trace form + 40-pin IDC diagram (`docs/controls-trace-form.md`,
  `docs/img/idc40-pinout.svg`, `docs/controls-pinout.md`)
- Original Arcade1Up hardware notes (`docs/original-hardware.md`)
- Fact-checked original Galaga 1981 reference specs from MAME source
- Build chronology (`docs/chronology.md`), references & attributions
  (`docs/references.md`), licensing (`docs/licensing.md`, `LICENSE`)

### Known open items
- Driver board bench test (kit not yet arrived)
- Control trace session results (worksheet issued, not yet filled)
- Power brick label verification
- Carrier schematic/layout, FPGA core (phase 3)

## [Unreleased]
- **Controls verified in game** (2026-12-07, Victor/Billy/Terence) through
  the TN9K prototype on the actual machine: stick L/R directions correct,
  FIRE and START 1P buttons work (`docs/controls-pin-map.md`,
  `docs/controls-pinout.md`)
- **FPGA core integrated** (`fpga/tn9k/`): standalone Tang Nano 9K Galaga
  prototype (3x TV80 Z80, 06xx/51xx/54xx behavioral customs, tilemap +
  64 sprites + starfield, 3-voice WSG + IIR filter, 720x480p59.94 HDMI with
  48 kHz HDMI audio, rotated 2x viewport). Builds clean in Gowin
  (78% logic, 24/26 BSRAM). ROMs not included. Not yet bench-tested on this
  repo's hardware.
- **NFC coin insert proposed** (`docs/nfc-coin.md`): tap-to-play tokens
  (3D-printed shell + NFC sticker), 1 tap = 1 credit / special tokens = 3
  credits; carrier reserves J5 reader header, pin budget now ~21/35
- **Control pinout traced by Swee Seng** (2026-12-03): 18/40 ribbon pins
  mapped — first public documentation of the Arcade1Up Gen1 deck ribbon.
  `docs/controls-pinout.md` rewritten with traced results + credits;
  raw log kept as `docs/controls-pinout-trace-log.md`; README credits added
- Project repositioned as a **community build**: community ethos section in
  CONTRIBUTING (beginner tracks, mentoring, teach-back), learning/workshop
  labels on GitHub, ongoing community-activities section in roadmap
- Roadmap expanded into full working breakdown with acceptance criteria and
  milestone ladder (`docs/roadmap.md`); README roadmap now covers 6 phases
- GitHub Project board setup guide (`docs/project-board.md`): org-level
  kanban, phases, starter issues, labels
- Host confirmed: github.com/EDR2-Botiq (org already has TN9K_HDMI and
  TN9K_Invaders as prior Tang Nano 9K work); join instructions added to
  CONTRIBUTING (JOIN issue or contact@edr2.sg)
- Contributors-wanted call added (PCB designer, FPGA/Verilog, electronics,
  woodwork, artist — original artwork only)
- Carrier board toolchain/manufacturing decided: designed in EasyEDA,
  fabricated at JLCPCB (fab specs in `docs/adapter-pcb.md`)
- Amp module selected: PAM8403 board with integrated volume pot (no separate
  pot on carrier); carrier description + diagram updated
- Carrier board v1.0 proposed description: block diagram, connectors table,
  electrical summary, assembly philosophy (`docs/adapter-pcb.md`)
- Photos committed and renamed per convention: `ribbon-connector-idc40.png`,
  `driver-board-kit.png`, `amp-pam8403-module.png`
