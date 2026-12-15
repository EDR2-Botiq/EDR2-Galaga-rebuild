# Roadmap (expanded)

Summary table lives in README; this is the working breakdown. Statuses:
**[DONE]** / **[ACTIVE]** / **[NEXT]** / **[BLOCKED-BY]**.

## Phase 1 — Identify the machine — [DONE]

- [x] Cabinet ID: Arcade1Up Galaga, 2018 (`docs/findings.md`)
- [x] Display ID: AUO M170ETN01.1 (`docs/display.md`)
- [x] Stock architecture documented (`docs/original-hardware.md`)
- [x] Fact-check vs MAME source (`docs/references.md`)

## Phase 2 — Display bring-up — [ACTIVE]

- [x] Driver board selected (Taobao kit for M170ETN01.1)
- [x] Chain decided: 9K HDMI -> driver board -> panel; rotation handled in FPGA
- [ ] **Bench test** (BLOCKED-BY kit arrival): laptop HDMI -> kit -> panel
  - Accept: stable 1280x1024@60 image, no dead zones, backlight works
  - Record accepted input formats (native vs 1024x768/720p rescale)
- [ ] Decide final FPGA output format from test results
- [ ] Photograph kit + cable for docs (`photos/driver-board-*.jpg`)

## Phase 3 — FPGA core — [NEXT]

Order matters: video path first (visible progress), then CPU, then sound.

- [x] **3.1 Toolchain baseline** — Gowin EDA `V1.9.12.04` build (`Build-Galaga.ps1`)
  plus both SRAM and Embedded Flash programming (`programmer.exe` and
  `programmer_cli.exe` via `.agents/skills/tn9k-flashing/scripts/Flash-Tn9k.ps1`)
  verified end-to-end on our Tang Nano 9K (`0x1100481B`, 2026-12-15)
- [x] **3.2 Clocks** — prototype: one rPLL 27 -> 135 MHz TMDS; video 6.0765 MHz /
  CPU 3.038 MHz via NCO locked to the 59.94 Hz HDMI frame (`fpga/tn9k`).
  Timing verified clean in Gowin `V1.9.12.04` (2026-12-15: 0 setup/hold violations)
- [~] **3.3 HDMI frame** — prototype outputs 720x480p59.94, 2x rotated 576x448
  viewport; panel scaler format (1280x1024) still to be matched/tested.
  Original item: — static test pattern at the chosen format, pre-rotated
  portrait layout drawn on screen. Accept: correct image on the cab panel
- [x] **3.4 Z80 integration** (prototype: 3x TV80, `galaga_cpu_board.sv`; sim TBs in `fpga/tn9k/sim`) — — pick core (TV80/T80-class Verilog), instantiate
  3x, MAME memory map (galaga_map: ROM at 0x0000, videoram 0x8000, work RAM
  0x8800/9000/9800, I/O 0x7000), shared-bus arbitration for the 3-CPU design
- [x] **3.5 Video pipeline** (prototype: `galaga_video.sv` + 4-line ring buffer + single-BSRAM line-tagged sprite buffer + Namco 05xx 16-bit LFSR starfield; MAME screenshot comparison still open) — — 36x28 tilemap (2 bpp), 16x16 sprites (buffered,
  1-scanline delay), color PROM palette + LUT lookup, starfield per 05xx
  behavior. Accept: matches MAME screenshots on known frames
- [~] **3.6 ROM loading** — prototype bakes user ROMs into BRAM at build
  (`tools/Prepare-GalagaRoms.ps1`); SPI-flash loader not done. Original plan: user-provided ROM set converted to a flash image;
  loader tool (Python) writes onboard 32 Mbit SPI flash; CRC check at boot
- [~] **3.7 Input/I-O** (prototype: 51xx behavioral, debounced GPIO `left_n`/`right_n`/`fire_n`/`start1_n`/`coin1_n`; S2 = auto coin+start, S1 = soft reset; NFC tap pulse on pin 36 with `NFC_COINS_PER_TAP` coins per tap, no auto start; **FREE PLAY** `dip_b = 8'h90` + 51xx `0xA0` credit pinning hardwired while physical DIP/VOL/START 2P pins are reserved in `galaga.cst`) — — 51xx register-level re-implementation reading carrier
  GPIO (pull-ups + debounce); free-play DIP default for NFC deployment
- [~] **3.8 Sound** (prototype: 3-voice WSG + full Namco 54xx SFX: Fujitsu MB8844 4-bit MCU soft-core in `mb8844.sv` executing `54xx.bin` + 3 parallel MFB bandpass biquad filters in `galaga_54xx.sv` -> HDMI 48 kHz audio — the primary path; audio extracted by the LCD driver board -> PAM8403. Fallback path: RTL I2S transmitter -> PCM5102 module (DNP unless needed) -> same PAM8403; JP3/JP4 select the left/right source. Bench: confirm the driver board exposes audio out) — — WSG 3-voice; 54xx explosion generator via discrete model
  (MAME `galaga_discrete` as reference); I2S -> PCM5102. Accept: recognizable
  Galaga theme + shots/explosions on real speaker
- [ ] **3.9 Playable milestone** — attract mode + full game on desk bench
  (carrier + panel, before cab)

## Phase 4 — Carrier board — [NEXT, parallel with 3.1-3.5]

- [x] **4.1 Trace session** — done 2026-12-03 (Swee Seng): 18/40 pins mapped,
  `docs/controls-pinout.md`; 4 small bench items remain (pin-1 orientation,
  L/R direction, VOL polarity, grounds 29-32)
- [ ] **4.2 Brick label** — 12 V rating confirmed (swap decision if 2 A only)
- [ ] **4.3 EasyEDA schematic** — from `docs/adapter-pcb.md` block diagram;
  9K pin assignment from official bit-map
- [ ] **4.4 v0.9 breakout** — IDC + breakout pads gerbers to JLCPCB
- [ ] **4.5 v1.0 final carrier** — layout + ENIG order (qty 5); assemble and
  bench: power rails, IDC loopback, audio path
- [ ] **4.6 Driver board power-in** — 12 V wiring from carrier (J2)

## Phase 5 — Cabinet integration — [BLOCKED-BY 3.9 + 4.5]

- [ ] Mount carrier + driver board on cab shelf (standoffs, strain relief)
- [ ] Deck ribbon -> carrier, controls test every switch
- [ ] Speaker swap-in test, volume pot reachability check
- [ ] Cable dressing; re-use stock harness only, no cuts
- [ ] Safety review (per CONTRIBUTING): no mains on modded parts, fuse check,
  photos documented

## Phase 6 — Public deployment

- [ ] Free play + attract mode config for venue use
- [ ] Endurance test: 8 h continuous run, thermal check (buck + driver board)
- [ ] Original artwork install (new art only — trademark-safe)
- [ ] Venue signage: "rebuilt by EDR2" card + QR code
- [ ] Public-facing GitHub Pages site (QR target; decision deferred until
  phase 6 — Settings -> Pages, served from /docs or Actions build;
  content = rebuild story, photos, credits, link to repo)
- [ ] NFC coin insert (`docs/nfc-coin.md`): tap-to-play tokens —
  3D-printed shells with embedded NFC stickers, 1 tap = 1 credit, special
  tokens = 3 credits; reader on the carrier's reserved J5 header. RTL side
  ready: tap pulse input (pin 36), `NFC_COINS_PER_TAP` coins per tap,
  never auto-starts — player presses START 1P/2P
- [ ] Maintenance guide (docs/): how to power-cycle, replace modules, ROM reload
- [ ] Handover: play test by non-team members, feedback round

## Ongoing — community build activities (all phases)

- [ ] Build/learn sessions at the EDR² space per workstream (bench nights:
      electronics + FPGA; workshop days: woodwork + art)
- [ ] Mentor pairing on every `good first issue` / learning-track task
- [ ] "What we learned" write-up per roadmap milestone (docs/learning/)
- [ ] Build log photos after every physical session (photos/build-log/)
- [ ] Community showcase when the machine goes public: invite the people who
      built it, credit all contributors in the README/release

## Milestone ladder (for the GitHub Project board)

`bench-test` -> `first-frame` -> `cpu-boots` -> `sprites-on-screen` ->
`sound-on` -> `desk-playable` -> `cab-playable` -> `public-ready`
