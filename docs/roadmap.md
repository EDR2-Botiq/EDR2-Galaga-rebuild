# Roadmap

See the [chronology](chronology.md) for dated bench results and the
[project board](https://github.com/orgs/EDR2-Botiq/projects/1) for assignments.

## Phase 1 — Machine identification complete

- [x] Identify the [2018 Arcade1Up cabinet](findings.md) and [stock electronics](original-hardware.md).

## Phase 2 — Display path selected

- [x] Test the original panel kit and switch to a [standalone HDMI monitor](display.md).
- [ ] Confirm fit and photograph the selected monitor in the cabinet.

## Phase 3 — FPGA bench prototype

- [x] Build and program the Tang Nano 9K using [Gowin](programming.md).
- [x] Integrate three Z80s, shared memory and user-supplied ROMs.
- [x] Generate 720p60 video with CRT filtering and 48 kHz HDMI audio.
- [x] Check Left, Right, Fire and START 1P on hardware.
- [x] Confirm that pressing S2 during play adds a credit without looping audio.
- [ ] Compare representative frames against the reference for sprite, tile and starfield behavior.
- [ ] Verify a full game with the assembled carrier and cabinet deck on the bench.

See the [FPGA README](../fpga/tn9k/README.md) for the current architecture,
timing results and regression tests.

## Phase 4 — Carrier board in progress

- [x] Trace the [40-pin deck ribbon](controls-pinout.md) and capture the [carrier schematic](adapter-pcb.md).
- [ ] Complete the [bench checks](pin-sheet.md#open-checks) and verify the power brick label.
- [ ] Review module fit, power and protection before layout.
- [ ] Fabricate and test the v0.9 breakout.
- [ ] Lay out, fabricate and bench-test the v1.0 carrier.

## Phase 5 — Cabinet integration after carrier and bench testing

- [ ] Mount carrier + standalone HDMI LCD monitor in cab (standoffs, strain relief)
- [ ] Deck ribbon -> carrier, controls test every switch
- [ ] Check HDMI audio and monitor volume access
- [ ] Cable dressing; re-use stock harness only, no cuts
- [ ] Safety review (per CONTRIBUTING): no mains on modded parts, fuse check,
  photos documented

## Phase 6 — Public deployment

- [ ] Free play + attract mode config for venue use
- [ ] Endurance test: 8 h continuous run, thermal check (buck, FPGA and monitor)
- [ ] Original artwork install (new art only — trademark-safe)
- [ ] Venue signage: "rebuilt by EDR2" card + QR code
- [ ] Public-facing GitHub Pages site (QR target; decision deferred until
  phase 6 — Settings -> Pages, served from /docs or Actions build;
  content = rebuild story, photos, credits, link to repo)
- [ ] NFC coin insert (`docs/nfc-coin.md`): tap-to-play tokens —
  3D-printed shells with embedded NFC stickers, 1 tap = 1 credit, special
  tokens = 3 credits; reader on the carrier's reserved J5 header. RTL side
  ready: tap pulse input (pin 36), `NFC_COINS_PER_TAP` coins per tap,
  never auto-starts — player presses START 1P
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
