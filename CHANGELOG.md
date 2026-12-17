# Changelog

Format: [semver](https://semver.org/) adapted for a hardware+docs project —
major = core working / cabinet playable, minor = milestone completed,
patch = doc/fix corrections. Dates are UTC.

## Unreleased

- Documented the NFC admin web UI requirements and the reader checks for active, inactive and unknown tags.

- Routed the 96 × 91 mm EasyEDA carrier. J4 carries deck controls, ground and optional speaker audio on pins 39/40. The separately wired rocker leaves pads 35/36 open.
- Synchronized the Tang pin constraints with the carrier. The ESP32 sends one active-low Coin 1 trigger per accepted NFC tap through Grove J5 pin 1, the two DIP banks share I²C with the EEPROM, and the optional amplifier uses FPGA pins 27/28/30.

## [v0.1.0] — 2026-12-02

Documentation milestone: machine identified, display identified, carrier
board concept locked, trace session packaged.

### Added
- Machine ID: Arcade1Up Galaga cabinet, 2018 ([Machine identification](docs/handbook.md#section-findings))
- Display: AUO M170ETN01.1 17" 1280x1024, dual-channel LVDS; datasheet in
  `docs/datasheets/` ([Display setup](docs/handbook.md#section-display))
- Driver-board (HDMI->LVDS) assessment and bench-test plan ([Display setup](docs/handbook.md#section-display))
- Carrier board concept: 9K footprint, 40-pin IDC, power tree (LM2596-5.0),
  audio chain (I2S -> PCM5102 -> pot -> PAM8403), 9K pin budget
  ([Carrier assembly guide](docs/handbook.md#section-adapter-pcb))
- Control trace form + 40-pin IDC diagram (`docs/controls-trace-form.md`,
  `docs/img/idc40-pinout.svg`, [Cabinet ribbon trace](docs/handbook.md#section-controls-pinout))
- Original Arcade1Up hardware notes ([Original cabinet hardware](docs/handbook.md#section-original-hardware))
- Fact-checked original Galaga 1981 reference specs from MAME source
- Build chronology ([Build chronology](docs/handbook.md#section-chronology)), references & attributions
  ([Sources and attributions](docs/handbook.md#section-references)), licensing ([Licensing](docs/handbook.md#section-licensing), `LICENSE`)

### Known open items
- Driver board bench test (kit not yet arrived)
- Control trace session results (worksheet issued, not yet filled)
- Power brick label verification
- Carrier schematic/layout, FPGA core (phase 3)

## [Unreleased]

### Current carrier revision

- Routed the 94 × 78 mm carrier with five plated M3 holes, two arcade DIP banks and the through-hole LM2596 5 V regulator. The HDMI-first build leaves the optional MAX98357A mono speaker circuit unpopulated.
- Added a 256-byte 24LC02B/P EEPROM on 3.3 V I²C. High-score save and restore remain firmware TODOs. [Build guide](docs/handbook.md#section-adapter-pcb) · [Parts budget](docs/handbook.md#section-budget) · [Carrier TODOs](docs/handbook.md#carrier-todos)

### Earlier development
- **EasyEDA Pro + official MCP adopted** ([EasyEDA project workflow](docs/handbook.md#section-easyeda-mcp)): carrier
  board toolchain corrected from the Std/online editor to the **Pro desktop
  client** (v4.1.70+ required for the built-in `easyeda-pro` CLI; team runs
  4.1.126). The client's own `--mcp stdio` server is wired into OpenCode and
  verified live (`easyeda-pro doctor` green, command tree responding).
  Contributors: use Pro desktop, keep the editor running, follow the CLI-for-AI
  guide; power path and ribbon protection stay human-reviewed
- **Audio architecture: dual path** (2026-12-07) — Path 1: HDMI audio
  extracted by the LCD driver board → jumper → PAM8403 → speaker (primary).
  Path 2: 9K I2S (RTL keeps driving pins 19/20/21) → PCM5102 module → same
  jumper → PAM8403 (fallback, **DNP if HDMI audio passes bench**). 1x3
  jumper header JAUD selects; docs updated ([Carrier assembly guide](docs/handbook.md#section-adapter-pcb), [Technician pin sheet](docs/handbook.md#section-pin-sheet),
  roadmap 3.8) — **bench must confirm the driver board exposes an audio
  output** ([Display setup](docs/handbook.md#section-display) test)
- **EasyEDA Pro carrier schematic started** (`hardware/Galaga Rebuild/`,
  via the official MCP): 5-page structure, power page placed (barrel jack,
  PTC + SS34 protection, LM2596 module header, 12 V daisy-chain out),
  J4 IDC40 2.54 mm + full 40-pin breakout headers with net labels,
  spare headers. Corrected the toolchain line in [Carrier assembly guide](docs/handbook.md#section-adapter-pcb)
  (Pro desktop, not Std/online)
- **Bench pin sheet** ([Technician pin sheet](docs/handbook.md#section-pin-sheet)): one-page technician reference —
  ribbon hookup table, NFC/I2S wiring, DIP quick tables with factory ON
  patterns, full pin list, bench checklist
- **DIP switch settings named** ([DIP switch settings](docs/handbook.md#section-dip-switches)): all 16 switches
  mapped to the original Galaga functions from the MAME `galaga.cpp` driver
  tables — coinage (incl. free play), bonus fighter, lives, difficulty,
  demo sound, freeze, rack test, cabinet type; factory-default ON patterns
  derived and verified against the shipped `8'h97`/`8'hF4`. Documented the
  RTL-vs-board bank name swap (`dip_a_n` = original DIPSW B)
- **Controls expansion in the TN9K RTL** (2026-12-07, needs Gowin build to
  verify the new pins): onboard S2 = auto coin + Start 1P and S1 = soft reset
  (roles swapped); START 2P button (pin 33); cabinet 3-position VOL switch
  lines (pins 34/35, both open = MED confirmed; A/B = LOW/HIGH pending bench);
  NFC coin tap input (pin 36, PN532 reader circuit) — 1 tap =
  `NFC_COINS_PER_TAP` coins (parameter, default 1), no auto start; two 8-way
  physical DIP banks (16 pins, active-low, latched while the core is in
  reset); I2S output (pins 19/20/21) kept as spare — audio path now rides
  the HDMI stream to the driver board. Pin budget ~28 of ~35
- **Controls verified in game** (2026-12-07, Victor/Billy/Terence) through
  the TN9K prototype on the actual machine: stick L/R directions correct,
  FIRE and START 1P buttons work ([Control-to-FPGA mapping](docs/handbook.md#section-controls-pin-map),
  [Cabinet ribbon trace](docs/handbook.md#section-controls-pinout))
- **FPGA core integrated** (`fpga/tn9k/`): standalone Tang Nano 9K Galaga
  prototype (3x TV80 Z80, 06xx/51xx/54xx behavioral customs, tilemap +
  64 sprites + starfield, 3-voice WSG + IIR filter, 720x480p59.94 HDMI with
  48 kHz HDMI audio, rotated 2x viewport). Builds clean in Gowin
  (78% logic, 24/26 BSRAM). ROMs not included. Not yet bench-tested on this
  repo's hardware.
- **NFC coin insert proposed** ([NFC tokens](docs/handbook.md#section-nfc-coin)): tap-to-play tokens
  (3D-printed shell + NFC sticker), 1 tap = 1 credit / special tokens = 3
  credits; carrier reserves J5 reader header, pin budget now ~21/35
- **Control pinout traced by Swee Seng** (2026-12-03): 18/40 ribbon pins
  mapped — first public documentation of the Arcade1Up Gen1 deck ribbon.
  [Cabinet ribbon trace](docs/handbook.md#section-controls-pinout) rewritten with traced results + credits;
  raw log kept as `docs/controls-pinout-trace-log.md`; README credits added
- Project repositioned as a **community build**: community ethos section in
  CONTRIBUTING (beginner tracks, mentoring, teach-back), learning/workshop
  labels on GitHub, ongoing community-activities section in roadmap
- Roadmap expanded into full working breakdown with acceptance criteria and
  milestone ladder ([Project TODO checklist](docs/handbook.md#section-roadmap)); README roadmap now covers 6 phases
- GitHub Project board setup guide ([GitHub project board](docs/handbook.md#section-project-board)): org-level
  kanban, phases, starter issues, labels
- Host confirmed: github.com/EDR2-Botiq (org already has TN9K_HDMI and
  TN9K_Invaders as prior Tang Nano 9K work); join instructions added to
  CONTRIBUTING (JOIN issue or contact@edr2.sg)
- Contributors-wanted call added (PCB designer, FPGA/Verilog, electronics,
  woodwork, artist — original artwork only)
- Carrier board toolchain/manufacturing decided: designed in EasyEDA,
  fabricated at JLCPCB (fab specs in [Carrier assembly guide](docs/handbook.md#section-adapter-pcb))
- Amp module selected: PAM8403 board with integrated volume pot (no separate
  pot on carrier); carrier description + diagram updated
- Carrier board v1.0 proposed description: block diagram, connectors table,
  electrical summary, assembly philosophy ([Carrier assembly guide](docs/handbook.md#section-adapter-pcb))
- Photos committed and renamed per convention: `ribbon-connector-idc40.png`,
  `driver-board-kit.png`, `amp-pam8403-module.png`
