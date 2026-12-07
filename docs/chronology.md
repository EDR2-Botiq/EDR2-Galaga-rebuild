# Build chronology

Timeline of the EDR2 Galaga rebuild. Newest at the bottom. Artifacts link to
docs/photos where they live in the repo.

| # | Date | Event |
|---|------|-------|
| 1 | 2026-12 | Project kickoff. Repo scaffolded: README, CONTRIBUTING, docs layout. Team: Tang Swee Seng (lead), Terence Ang (support). Host: EDR2 GitHub, public repo. |
| 2 | 2026-12-02 | **Machine identified** (phase 1 done): panel label photo from Swee Seng → Arcade1Up "Galaga" home cabinet, 2018 (date code `Gi201809`). Not an original Namco cab. → `docs/findings.md` |
| 3 | 2026-12-02 | **Display identified** (phase 2 done): AUO M170ETN01.1 17" 1280x1024 panel (initially misread as Innolux; datasheet corrected the maker). Datasheet saved to `docs/datasheets/`. → `docs/display.md` |
| 4 | 2026-12-02 | Direct-LVDS feasibility checked for larger Tang boards (Nano 20K, Primer 25K): not practical (I/O limits / MIPI pins not exposed). **Decision: 9K + HDMI→LVDS driver board.** → `docs/display.md` |
| 5 | 2026-12-02 | **HDMI→LVDS driver board kit ordered** by Swee Seng: ¥36.80 Taobao kit marketed specifically for M170ETN01.1 (HDMI+VGA scaler, built-in WLED constant-current driver, panel-matched cable). Awaiting delivery; bench test on arrival. |
| 5a | 2026-12-02 | **Tang Nano 9K ordered** by Terence Ang. On arrival: install Gowin EDA, run blink + TN9K_HDMI examples (roadmap 3.1), confirm onboard HDMI output before anything else. |
| 6 | 2026-12-02 | **Dead main board photo** received, rotated/cropped into `photos/stock-board-top-cropped.png`; stock-board observations logged. → `docs/findings.md`, `docs/original-hardware.md` |
| 7 | 2026-12-02 | Hardware research: Arcade1Up Gen1 architecture (main board + control deck + switch wiring); panel interface facts (dual-channel LVDS, 30-pin, 5 V, WLED 6-pin); **no public pinout exists for the 40-pin deck ribbon** — we document it first. → `docs/original-hardware.md`, `docs/references.md` |
| 8 | 2026-12-02 | **Carrier board concept adopted**: replace the dead main board 1:1 with a mountable PCB holding the 9K, 40-pin IDC header, power (LM2596-5.0 buck from the original 12 V brick), audio (I2S → PCM5102 → analog volume pot → PAM8403). → `docs/adapter-pcb.md` |
| 9 | 2026-12-02 | Ribbon connector identified from photo: **40-pin (2x20) 2.54 mm keyed IDC**. 9K pin budget verified: ~16 of ~35 GPIO used. → `docs/adapter-pcb.md` |
| 10 | 2026-12-02 | Trace worksheet + connector diagram created for the field session: `docs/controls-trace-form.md`, `docs/img/idc40-pinout.svg`, guess table in `docs/controls-pinout.md`. |
| 11 | 2026-12-02 | Pre-commit review + fact-check against the MAME `galaga.cpp` driver source: corrected CPU count (3x Z80, not 2x), corrected Namco customs list (no 58xx in Galaga; 06xx/07xx/08xx/51xx/54xx + video 02xx/04xx/05xx), raster note (native 288x224, rotated in cab), refresh 60.606 Hz. Sources committed in `docs/references.md`. Git initialized. |
| 12 | 2026-12-02 | **GitHub Project created**: "Galaga rebuild" at github.com/orgs/EDR2-Botiq/projects/1 — Status + Phase fields, 6 labels, 14 starter issues (#1-#14) opened and linked as cards with phases. |
| 13 | 2026-12-03 | **Control trace completed** by Swee Seng: 18/40 ribbon pins mapped (2 starts, FIRE, L/R stick, VOL+/-, power switch, speaker, 6 grounds) — raw log `docs/controls-pinout-trace-log.md`, canonical map `docs/controls-pinout.md`. Key finding: no power rails on the ribbon; deck is passive switches. 4 small bench items remain. |
| 14 | 2026-12-03 | **NFC coin insert proposed** (Swee Seng/Terence idea): tap-to-play NFC tokens — 3D-printed shells with embedded stickers, 1 tap = 1 credit, special tokens = 3 credits. Concept doc `docs/nfc-coin.md`; carrier reserves a J5 reader header (~21/35 GPIO). |
| 14a | 2026-12-05 | **FPGA core prototype integrated** as `fpga/tn9k/` (from standalone TN9K-Galaga); Gowin build verified from the new location. Differs from earlier plan: 720x480p HDMI + HDMI audio, ROMs baked into BRAM. → `fpga/tn9k/README.md` |
| 14b | 2026-12-05 | **HDMI→LVDS driver board kit arrived.** Bench test (`docs/display.md`) pending. |
| 14c | 2026-12-07 | **Controls verified in game** on the actual machine by Victor, Billy and Terence: stick directions correct (`joy_n[0]`/IDC 21 = Left, `joy_n[1]`/IDC 22 = Right), FIRE and START 1P buttons confirmed. L/R bench item closed. → `docs/controls-pin-map.md`, `docs/controls-pinout.md` |
| 14d | 2026-12-07 | **Field note:** after a few games the direction stick feels a bit sticky. Directions still register correctly, so it is mechanical (stock 2-way stick), not wiring/RTL. Follow-up: clean and silicone-lube the shaft, inspect microswitches and dust cover; replacement stick is the fallback. |
| 15 | — | **Upcoming:** driver-board bench test · 3 trace bench items (pin-1 orientation, VOL polarity, grounds) · carrier schematic · FPGA core (phase 3) |
