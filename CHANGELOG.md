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
- Consolidated the [FPGA tools](fpga/tn9k/README.md#simulation). Use
  `Prepare-GalagaRoms.ps1` for both full sets and custom CPU dumps, and
  `Test-Galaga.ps1 -Suite Boot` for the former program ROM test. Simulation
  and synthesis now share `rtl/galaga_core.f`.
- Merged the cabinet hookup guide and its PDF into the [bench pin sheet](docs/pin-sheet.md).
  The [programming guide](docs/programming.md) covers both GUI and CLI use.
- **Fixed the S2 sound loop on Tang Nano 9K.** During play, S2 now adds
  one credit and plays one coin chime at default coinage. At the title
  screen it still starts a one-player game. Confirmed on hardware after
  programming the 720p CRT build. See the [51xx fix and regression tests](fpga/tn9k/README.md#credit-and-audio-regression-tests).
- **TN9K flashing skill, programming guide & verified CLI workflow** (2026-12-15):
  added contributor programming guide (`docs/programming.md`) and project-scoped
  `tn9k-flashing` skill (`.agents/skills/tn9k-flashing/SKILL.md` +
  `scripts/Flash-Tn9k.ps1`), and verified `programmer_cli.exe` end-to-end on
  Tang Nano 9K (`--cable-index 4 --frequency 15MHz`) for both volatile SRAM
  (`--operation_index 4`) and persistent Embedded Flash (`--operation_index 6`),
  along with BL702 `USB location:0` (`Win32Error=31`) replug recovery
- **Free play mode & clean Gowin V1.9.12.04 build** (2026-12-15): hardwired
  `dip_b = 8'h90` (FREE PLAY) in `galaga_tn9k_top.sv` and `0xA0` credit-byte
  pinning in `galaga_io_06xx.sv`; rebuilt bitstream in Gowin `V1.9.12.04`
  (79% logic, 24/26 BSRAM, 0 setup/hold violations; active `galaga.cst` pins
  including `nfc_coin_n` pin 36 pass P&R)
- **Control ports split & optional I/O pins reserved** (2026-12-12): replaced
  `joy_n[4:0]` with `left_n`/`right_n`/`fire_n`/`start1_n`/`coin1_n`; disabled
  physical DIP banks, VOL, START 2P, and I2S with pins reserved in `galaga.cst`;
  added `gw_sh.exe` auto-detection to `Build-Galaga.ps1` and `-use_sspi_as_gpio 1`
  to `build-galaga.tcl`
- **EasyEDA Pro + official MCP adopted** (`docs/easyeda-mcp.md`): carrier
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
  jumper header JAUD selects; docs updated (`adapter-pcb.md`, `pin-sheet.md`,
  roadmap 3.8) — **bench must confirm the driver board exposes an audio
  output** (`docs/display.md` test)
- **EasyEDA Pro carrier schematic started** (`hardware/Galaga Rebuild/`,
  via the official MCP): 5-page structure, power page placed (barrel jack,
  PTC + SS34 protection, LM2596 module header, 12 V daisy-chain out),
  J4 IDC40 2.54 mm + full 40-pin breakout headers with net labels,
  spare headers. Corrected the toolchain line in `docs/adapter-pcb.md`
  (Pro desktop, not Std/online)
- **Bench pin sheet** (`docs/pin-sheet.md`): one-page technician reference —
  ribbon hookup table, NFC/I2S wiring, DIP quick tables with factory ON
  patterns, full pin list, bench checklist
- **DIP switch settings named** (`docs/dip-switches.md`): all 16 switches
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
  FIRE and START 1P buttons work (`docs/pin-sheet.md`,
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
