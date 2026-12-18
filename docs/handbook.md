# Galaga rebuild handbook

The [product requirements](PRD.md) define what the finished cabinet must do and how to test it. Start with the [project TODO checklist](#section-roadmap) for open work. Use the [carrier assembly guide](#section-adapter-pcb) at the bench.

## Original forms and field records

- [Machine ID checklist](machine-id-checklist.md)
- [Control pin trace form](controls-trace-form.md)
- [Completed control trace log](controls-pinout-trace-log.md)

The original forms refer to the machine findings and controls pinout by their earlier filenames. Their results are in [Machine identification](#section-findings) and [Cabinet ribbon trace](#section-controls-pinout).

## Contents

- [Project TODO checklist](#section-roadmap)
- [Carrier board](#section-adapter-pcb)
- [Technician pin sheet](#section-pin-sheet)
- [Cabinet ribbon trace](#section-controls-pinout)
- [Control-to-FPGA mapping](#section-controls-pin-map)
- [DIP switch settings](#section-dip-switches)
- [Display setup](#section-display)
- [NFC tokens](#section-nfc-coin)
- [Machine identification](#section-findings)
- [Original cabinet hardware](#section-original-hardware)
- [EasyEDA project workflow](#section-easyeda-mcp)
- [GitHub project board](#section-project-board)
- [Build chronology](#section-chronology)
- [Sources and attributions](#section-references)
- [Licensing](#section-licensing)

<a id="section-roadmap"></a>

## Project TODO checklist

Start with the monitor check, the brick rating and the carrier fit check. These can run in parallel. The display result determines the final HDMI format and whether it plays the HDMI audio. Complete the carrier layout review before ordering boards.

This checklist brings together the repository build notes and all 14 GitHub issues open on 8 December 2026. Issue numbers link to the original discussions. Check boxes here record the remaining work on the current design.

### Phase 1 — Identify the machine — [DONE]

- [x] Cabinet ID: Arcade1Up Galaga, 2018 ([Machine identification](#section-findings))
- [x] Display ID: AUO M170ETN01.1 ([Display setup](#section-display))
- [x] Stock architecture documented ([Original cabinet hardware](#section-original-hardware))
- [x] Fact-check vs MAME source ([Sources and attributions](#section-references))

### Display bring-up

The HDMI-to-LVDS kit arrived on 5 December and failed the bench test with the original panel. The project retired the kit and selected a standalone HDMI LCD monitor instead. [Build chronology](#section-chronology) · [Display setup](#section-display)

- [x] Test the HDMI-to-LVDS kit. Result: no usable picture, so the original panel and kit are retired. ([#1](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/1), [#2](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/2))
- [ ] Confirm fit of the chosen standalone HDMI monitor in the cabinet and photograph it installed. The FPGA now outputs 720p60 with HDMI audio; check the monitor accepts that timing and plays audio. ([#1](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/1), [#7](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/7))

### FPGA core and desk playtest

The prototype integrates three TV80 CPUs, video, controls and sound. The 720p60 CRT build was programmed and checked on hardware on 2026-12-16. The remaining checks below use the carrier pinout and cabinet display. [FPGA build notes](../fpga/tn9k/README.md) · [Programming guide](programming.md) · [Bench pin sheet](#section-pin-sheet)

- [x] Reproduce the Gowin build and programming baseline on the team’s Tang, including the verified CLI workflow and the `tn9k-flashing` skill. Re-run place-and-route on the revised carrier constraints and check the pin and timing reports. ([#6](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/6))
- [x] Confirm the 720p60 frame with CRT filtering on a bench monitor. Compare known frames with MAME for tilemap, sprite, palette and starfield behavior. ([#7](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/7), [#9](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/9), [#12](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/12))
- [x] Verify S2 during play adds one credit with a single chime. The fix was confirmed on hardware after programming embedded flash. ([#10](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/10))
- [ ] Verify 51xx input behavior on the carrier, including START 2P, the direct DIP inputs at reset and the cabinet volume switch. The deck controls, NFC and HDMI audio still need a bench check on the revised carrier pins. ([#10](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/10))
- [ ] Compare the WSG music, shots and 54xx explosion with the arcade reference. Verify recognizable sound through the cabinet’s selected audio path. ([#11](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/11), [#12](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/12))
- [ ] Complete an attract-mode run and a full game on the desk with carrier and monitor before installing them in the cabinet.
- [ ] For the planned SPI-flash ROM loader, create the user-ROM image and programming tool and verify CRC at boot. The prototype already supports build-time ROM loading.

### Carrier TODOs

**Single-sided carrier (96 × 70 mm).** Follow the [carrier fabrication guide](../hardware/README.md). Phase 4 covers fabrication and bench testing. The carrier has been routed and checked in EasyEDA Pro and is ordered PCB-only from JLCPCB.

- [ ] **Fabrication.** Export Gerbers from the EasyEDA project, order the PCB from JLCPCB (PCB only, no assembly), hand-solder the parts and check continuity, then dry-fit the Tang, ribbon plug and the five M3 standoffs.
- [ ] **Power.** Power the Tang from USB-C only. Check for shorts across J3 pads 25 and 26 before inserting the module, then confirm 3.3 V at J3 pad 25.
- [ ] **Ribbon trace.** Confirm connector pin 1 by continuity, identify which of IDC 37/38 grounds on LOW and HIGH, and check IDC 29–32 against ground pin 14. Double-check the trace, photograph the plug orientation and update the [deck pinout](#section-controls-pinout). Left/right, fire and START 1P have already been verified in game. ([#3](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/3))
- [ ] **DIP banks.** Check each switch of SWA and SWB in both positions after a reset, then build and flash the direct-input bitstream.
- [ ] **Audio.** Check HDMI audio on the actual display. The carrier has no speaker output.
- [ ] **High scores.** Implement open-drain I²C save and restore for U4. Verify a blank EEPROM boots normally, a saved score survives power removal and an interrupted write leaves a usable record.

### Optional NFC tokens

- [ ] Select the PN532 breakout for the ESP32. Measure active current and check the budget at J5 before powering them from the Tang.
- [ ] Tap an unknown tag and check that J5 stays idle. Activate it in the admin web UI, remove it and tap again. Verify one pulse. Deactivate it and repeat the tap to verify zero pulses. Reactivate it and verify one pulse on the next tap.
- [ ] Verify the ESP32 pulses J5 once per tap, waits for removal before rearming, and produces pulses the FPGA debounce accepts. Test tap → credit → manual START for both players.
- [ ] Prototype the printed token shells. If using three-credit tokens, decide how the reader identifies them and test both credit values. [Reader interface and token plan](#section-nfc-coin)

### Cabinet integration

Begin after the desk playtest and carrier bench checks. [Cabinet controls](#section-controls-pinout) · [Community build guidance](../CONTRIBUTING.md)

- [ ] Service the sticky two-way stick. Clean and lubricate the shaft, inspect the dust cover and microswitches, then retest. Replace the stick if binding persists.
- [ ] Mount carrier + HDMI monitor on cab shelf (standoffs, strain relief). ([#13](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/13))
- [ ] Deck ribbon -> carrier, controls test every switch
- [ ] Verify cabinet volume switch positions and the selected audio output
- [ ] Cable dressing; re-use stock harness only, no cuts
- [ ] Safety review (per CONTRIBUTING): no mains on modded parts, fuse check,
  photos documented

### Phase 6 — Public deployment

- [ ] Free play + attract mode config for venue use
- [ ] Endurance test: 8 h continuous run, thermal check (monitor)
- [ ] Propose and install original marquee and side artwork. ([#14](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/14))
- [ ] Venue signage: "rebuilt by EDR2" card + QR code
- [ ] Public-facing GitHub Pages site (QR target; decision deferred until
  phase 6 — Settings -> Pages, served from /docs or Actions build;
  content = rebuild story, photos, credits, link to repo)
- [ ] Maintenance guide (docs/): how to power-cycle, replace modules, ROM reload
- [ ] Handover: play test by non-team members, feedback round

### Ongoing — community build activities (all phases)

- [ ] Build/learn sessions at the EDR² space per workstream (bench nights:
      electronics + FPGA; workshop days: woodwork + art)
- [ ] Mentor pairing on every `good first issue` / learning-track task
- [ ] "What we learned" write-up per roadmap milestone (docs/learning/)
- [ ] Build log photos after every physical session (photos/build-log/)
- [ ] Community showcase when the machine goes public: invite the people who
      built it, credit all contributors in the README/release

### Records and project decisions

- [ ] Photograph the stock board underside, chip markings and DC-jack silkscreen. Record the failure symptoms and ask Swee Seng about the black jumper near the jack. [Machine findings](#section-findings)
- [ ] Confirm licensing for the ACG525-derived FPGA core and record the project lead’s decision on the proposed additional hardware licence. [Licensing notes](#section-licensing)
- [ ] Reconcile the original tracker with the current design. The EasyEDA schematic and triple-Z80 integration are present. The earlier breakout-only board proposal has been superseded by the carrier PCB. Review the corresponding issues for closure or revised scope. ([#4](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/4), [#5](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/5), [#8](https://github.com/EDR2-Botiq/EDR2-Galaga-rebuild/issues/8))

### Milestone ladder (for the GitHub Project board)

`bench-test` -> `first-frame` -> `cpu-boots` -> `sprites-on-screen` ->
`sound-on` -> `desk-playable` -> `cab-playable` -> `public-ready`

<a id="section-adapter-pcb"></a>

## Carrier board

The 96 × 70 mm 2-layer carrier holds a removable Tang Nano 9K, the 40-pin deck ribbon (J4), two 8-position DIP banks (SWA, SWB), a 24LC02B/SN SOIC-8 EEPROM (U4, soldered on the copper side) and a two-position screw terminal for the NFC Coin 1 pulse (J5). USB-C powers the Tang and HDMI carries video and audio. Fabrication, assembly and mounting instructions are in the [carrier guide](../hardware/README.md). The schematic and PCB are in the [EasyEDA Pro project](<../hardware/Galaga Rebuild/Galaga Rebuild.eprj3>).

| Ref | Connection |
|---|---|
| J3 | Tang Nano 9K sockets. Pad 25 = 3.3 V out, pad 26 = GND. |
| J4 | Passive 40-pin deck ribbon: switch contacts and ground only. IDC 14 and 18 are GND. All other pins are open. |
| J5 | Two-position terminal. 1 = COIN (open-drain pulse from the ESP32 or a switch), 2 = GND. |
| SWA, SWB | DIP banks wired straight to FPGA pins. Both close to ground. |
| U4, C12, R56, R57 | 24LC02B/SN SOIC-8 EEPROM (copper-side SMD), 0805 bypass capacitor (copper-side SMD) and 4.7 kΩ I²C pull-ups. |
| R2, R4, R6, R8, R10, R12, R14, R16 | 330 Ω series resistors for the seven deck inputs and the NFC input. |

| Function, in signal order | FPGA package pins | J3 pads |
|---|---|---|
| Left, right, fire, start 1P, start 2P | 34, 33, 29, 42, 51 | 12, 11, 9, 16, 17 |
| Volume A, volume B, NFC tap | 25, 26, 57 | 5, 6, 22 |
| SWA 1–8 (core `dip_b`) | 77, 76, 40, 35, 41, 53, 48, 49 | 39, 38, 13, 14, 15, 18, 30, 29 |
| SWB 1–8 (core `dip_a`) | 63, 38, 37, 36, 39, 27, 28, 30 | 48, 1, 2, 3, 4, 7, 8, 10 |
| U4 SCL, SDA | 32, 31 | 27, 28 |

Leave the Tang microSD slot and LCD connectors empty because SWB and U4 use their pins.

### High-score EEPROM

U4 uses 7-bit address `0x50` with open-drain signalling. The part is a 24LC02B/SN in SOIC-8 on the copper side of the carrier; any pin-compatible SOIC-8 I²C 2 Kbit EEPROM fits because A0–A2 and WP are grounded. The current bitstream lacks score save and restore. [EEPROM specifications](https://www.microchip.com/en-us/product/24lc02b)

Galaga's five-entry high-score table occupies **45 bytes**. Each score uses six digit bytes and each name uses three initial bytes. The top score also appears separately in display RAM, so preserving both ranges takes **51 bytes** per save, following [MAME's Galaga high-score definition](https://github.com/mamedev/mame/blob/master/plugins/hiscore/hiscore.dat#L8854-L8864).

| Main CPU address range (inclusive) | Contents | Bytes |
|---|---|---:|
| `0x8A20–0x8A4C` | Five scores and initials | 45 |
| `0x83ED–0x83F2` | Top-score display copy | 6 |

**Proposed EEPROM layout.** Reserve two 64-byte slots at `0x00–0x3F` and `0x40–0x7F`. Each slot holds the 51 raw bytes in the order above, leaving 13 bytes for a format version, sequence number, checksum and validity marker. The 128 bytes at `0x80–0xFF` stay free for settings.

To tolerate interrupted writes, keep the last valid slot intact while updating the other. Invalidate the target slot first, write and verify its contents, then mark it valid. At startup, wait for the game to initialize its score table before restoring the newest valid copy. If neither slot passes validation, keep the game defaults.

### Why this beats rewiring

- Cabinet harness, deck, joystick and buttons stay stock
- The core becomes a plug-in module: swap or upgrade the 9K without touching the cab

<a id="section-pin-sheet"></a>

## Technician pin sheet

**Bench reference. Source of truth: `fpga/tn9k/boards/tn9k/galaga.cst`.**
Detailed docs: [Control-to-FPGA mapping](#section-controls-pin-map) (ribbon mapping),
[DIP switch settings](#section-dip-switches) (settings), [Cabinet ribbon trace](#section-controls-pinout) (deck side).

The revised carrier requires a bitstream built with its matching `galaga.cst`. Earlier in-game tests verified the deck contacts on the previous wiring. Repeat the control and audio checks on this revision.

---

### 1. Rules before wiring

1. **Each deck control closes to GND. The ESP32 provides an active-low open-drain Coin 1 pulse.** Never feed voltage
   into an FPGA pin. Inputs are active-low with internal pull-ups: pin reads
   0 = pressed / ON, 1 = released / OFF.
2. **Never connect anything to the 1.8 V bank** (onboard S1, S2, LEDs —
   pins 3, 4, 10, 11, 13, 14, 15, 16). Cabinet wiring uses 3.3 V pins only.
   The socket also exposes eight 1.8 V signals on **J3 pads 40–47** (FPGA package pins 79–86). All eight are intentional no-connects on the carrier. J3 pad 25 supplies 3.3 V to the carrier. J3 pad 26 is ground and pad 31 is the Tang's 5 V power input. These are **socket pad numbers**. [Sipeed Tang Nano 9K schematic, GW1NR sheet](https://learn.lushaylabs.com/content/files/2022/08/Tang_Nano_9K_3672_schematic.pdf#page=2)
3. Ribbon ground = IDC **14, 18** (confirmed); **29, 30, 31, 32** probable —
   beep each to 14 before trusting.
4. If Gowin rejects a constraint, verify the selected device and trace that signal from the routed J3 pad to its package pin before changing the CST.

---

### 2. Cabinet ribbon hookup (40-pin IDC → FPGA)

The seven control inputs reach the FPGA through 330 Ω resistors. Each deck switch closes to ribbon ground. The rocker is wired separately.

| IDC | Deck switch | → FPGA pin | Signal | Verify | Note |
|---:|---|---:|---|---|---|
| 21 | **Joystick LEFT** | 34 | `left_n` | bench test pending | |
| 22 | **Joystick RIGHT** | 33 | `right_n` | bench test pending | |
| 23 | **FIRE** | 29 | `fire_n` | bench test pending | |
| 12 | **START 1P** | 42 | `start1_n` | bench test pending | |
| 11 | **START 2P** | 51 | `btn_start2_n` | new | |
| 37 | **VOL line A** (3-pos switch) | 25 | `vol_a_n` | new | both 37+38 open = MED (confirmed) |
| 38 | **VOL line B** (3-pos switch) | 26 | `vol_b_n` | new | which line = LOW vs HIGH: bench test |
| 14, 18 | Ground | board GND | — | confirmed | |
| 29–32 | Possible deck grounds | — | — | continuity unconfirmed | NC on carrier |
| 19, 20 | Up/Down connector | — | — | — | unused on Galaga (2-way stick) |
| 35, 36 | Power rocker | — | — | — | Direct-wired rocker; both carrier pads are NC |
| 39, 40 | Speaker pair | — | — | — | Not connected on the 2-layer carrier; audio is HDMI-only |

No coin switch on the deck — coins come from the **NFC reader** (below) or
the onboard S2 button.

---

### 3. Non-ribbon connections

#### Carrier EEPROM

U4 SCL and SDA reach J3 pads 27 and 28, respectively (FPGA pins 32 and 31). R56 and R57 pull each line up to 3.3 V. U4 uses 7-bit address 0x50. The DIP banks no longer share this bus. They connect straight to FPGA pins (see the DIP sections below).

#### ESP32 Coin 1 pulse → FPGA pin 57

| Reader wire | FPGA pin | Signal |
|---|---:|---|
| Tap/detect output (active-low pulse per tap) | 57 | `nfc_coin_n` |
| J5 pin 3 (leave open for an externally powered ESP32) | 3.3 V rail | — |
| GND | GND | — |

Each tap = `NFC_COINS_PER_TAP` coins (top-level parameter, default 1), added
as 50 ms coin pulses 100 ms apart. **Taps never auto-start** — the player
presses START 1P or 2P. The ESP32 handles the PN532 locally. [NFC interface](#section-nfc-coin)

#### Audio

Audio is HDMI-only. The 2-layer carrier has no amplifier, no I²S pins and no speaker output, so J4 pins 39 and 40 are left open. The monitor HDMI audio check ([Display setup](#section-display)) is the only audio path.

---

### 4. Onboard only — do NOT wire to the cabinet (1.8 V bank)

| Pin | Item | Function |
|---:|---|---|
| 3 | S2 | **Coin + Start 1P** in one press (auto-sequenced) |
| 4 | S1 | **Soft reset** (also re-latches DIP settings) |
| 10 | LED 1 | PLL lock |
| 11 | LED 2 | Left held |
| 13 | LED 3 | Right held |
| 14 | LED 4 | Fire held |
| 15 | LED 5 | Coin or Start activity |
| 16 | LED 6 | Heartbeat |

---

### 5. DIP switches — 2 banks × 8

Switch **ON = closed to GND** (bit = 1). Changes take effect at power-on or
after **S1 reset** — never mid-game. Full tables: [DIP switch settings](#section-dip-switches).

#### SWB, FPGA pins 63, 38, 37, 36, 39, 27, 28, 30 (RTL `dip_a` = original **DIPSW B**)

| Switch | Pin | Setting | off | on |
|---:|---:|---|---|---|
| 1+2 | 63, 38 | Difficulty | off+off = **Medium** | on/off = Hard, off/on = Hardest, on/on = Easy |
| 3 | 37 | unused | | |
| 4 | 36 | Demo sound | **on** (attract audible) | muted |
| 5 | 39 | Freeze test | screen freezes | **normal** |
| 6 | 27 | Rack test | service screens | **normal** |
| 7 | 28 | unused | | |
| 8 | 30 | Cabinet | cocktail | **upright** |

#### SWA, FPGA pins 77, 76, 40, 35, 41, 53, 48, 49 (RTL `dip_b` = original **DIPSW A**)

| Switch | Pin | Setting |
|---:|---:|---|
| 1–3 | 77, 76, 40 | **Coinage** (see below) |
| 4–6 | 35, 41, 53 | **Bonus fighter** (see below) |
| 7–8 | 48, 49 | **Lives**: off+off = 2, on+off = 4, **off+on = 3**, on+on = 5 |

Coinage combos (switches 1/2/3, ON = X):

| 1 | 2 | 3 | Coins per play |
|---|---|---|---|
| | | | free play |
| X | | | 2→3 |
| | X | | 3→1 |
| X | X | | 1→2 |
| | | X | 4→1 |
| X | | X | 1→3 |
| | X | X | 2→1 |
| X | X | X | **1→1 (factory)** |

Bonus fighter combos (switches 4/5/6): none · 30K/every 100K · **20K/70K/every 70K (factory)** · 20K+60K · 20K/60K/every 60K · 30K/120K · 20K/80K · 30K+80K — in switch order 000→111.

#### Factory default ON patterns

| Bank | Switches ON | Result |
|---|---|---|
| SWB bank | 3, 5, 6, 7, 8 | Medium · demo sound · normal · upright |
| SWA bank | 1, 2, 3, 5, 8 | 1 coin 1 play · bonus 20K/70K · 3 lives |

For one tap per credit, set SWA switches 1, 2 and 3 ON, then reset to load the switches.

---

### 6. Full FPGA pin list (by pin number)

| Pin | Signal | Dir | Function | Status |
|---:|---|---|---|---|
| 3 | `btn_s2_n` | in | S2 coin+start (onboard) | proven |
| 4 | `btn_s1_n` | in | S1 soft reset (onboard) | proven |
| 10–16 | `led_n[0..5]` | out | LEDs (pins 10,11,13,14,15,16) | proven |
| 29 | `fire_n` | in | FIRE (IDC 23) | bench test pending |
| 42 | `start1_n` | in | START 1P (IDC 12) | bench test pending |
| 51 | `btn_start2_n` | in | START 2P (IDC 11) | new |
| 25 | `vol_a_n` | in | VOL line A (IDC 37) | new |
| 26 | `vol_b_n` | in | VOL line B (IDC 38) | new |
| 57 | `nfc_coin_n` | in | NFC tap pulse | new |
| 63, 38, 37, 36, 39, 27, 28, 30 | `swb_n[0..7]` | in | SWB 1–8, inverted into core `dip_a` | direct, bench check pending |
| 34 | `left_n` | in | LEFT (IDC 21) | bench test pending |
| 33 | `right_n` | in | RIGHT (IDC 22) | bench test pending |
| 50 | `coin1_n` | in | Spare bench Coin 1 (not on carrier) | spare |
| 52 | `clk` | in | 27 MHz oscillator | proven |
| 68/69 | `hdmi_clk_n/p` | out | TMDS clock | proven |
| 77, 76, 40, 35, 41, 53, 48, 49 | `swa_n[0..7]` | in | SWA 1–8, inverted into core `dip_b` | direct, bench check pending |
| 32, 31 | `save_scl`, `save_sda` | open-drain | U4 EEPROM at J3 pads 27, 28 | bench check pending |
| 70–75 | `hdmi_data_n/p[0..2]` | out | TMDS data | proven |

See the carrier socket table in [Carrier board](#section-adapter-pcb) for physical J3 pad numbers. Cabinet Coin 1 comes from the ESP32 on J5 pin 1 via R16, J3 pad 22 and FPGA pin 57. The carrier ties the game core’s Coin 2 input inactive in RTL.

---

### 7. Bench checklist (open)

1. Gowin build: check the package pins against the J3 socket table and review the pin and timing reports.
2. CON1 pin-1 orientation (ribbon red stripe).
3. VOL switch: record which of IDC 37/38 grounds on LOW and on HIGH.
4. Grounds: beep IDC 29–32 to IDC 14.
5. ESP32 and PN532: build and test tap → pin 57 pulse.
6. Player flow check: tap → INSERT CREDIT → press START 1P/2P → game starts.

<a id="section-controls-pinout"></a>

## Cabinet ribbon trace

**TRACED** — measured by continuity testing by **Swee Seng, 2026-12-03**.
Raw field log: `docs/controls-pinout-trace-log.md`. Method: continuity mode,
power off, probe connector pin -> IDC pin. Worksheet was
`docs/controls-trace-form.md`.

### Board

- Control-deck PCB silkscreen: **"Galaga / Pac-Man / Space Invader"** — one
  shared board across three cabinet types (explains unused pins)
- 40-pin IDC header: **CON1** (2 rows of 20)
- Galaga deck: 2-way joystick + FIRE + 2x START + VOL +/- + OFF/ON + speaker

### Traced signals

| IDC pin | Connector | Conn pin | Function | Status |
|---|---|---|---|---|
| 11 | Start P2 | 1 | START 2P | Confirmed |
| 12 | Start P1 | 1 | START 1P | Confirmed |
| 21 | Right/Left | 3 | Left | Confirmed |
| 22 | Right/Left | 1 | Right | Confirmed |
| 23 | P1-A | 1 | FIRE | Confirmed |
| 35 | Power | 1 | Power switch side A | Confirmed |
| 36 | Power | 2 | Power switch side B | Confirmed |
| 37 | VOL | 1 | Volume signal | up/down unconfirmed |
| 38 | VOL | 2 | Volume signal | up/down unconfirmed |
| 39 | SPK | 2 | Speaker + | Confirmed |
| 40 | SPK | 1 | Speaker - | Confirmed |

### Ground

Shared ground net: IDC **14, 18** confirmed; **29, 30, 31, 32** probable
(each still needs a beep-to-14 check).

Connector ground pins: Start P1 pin 2, Start P2 pin 2, FIRE pin 2,
Down/UP pins 2+4, Right/Left pins 2+4, VOL pin 3.

### Unused / not on the ribbon

- IDC 19, 20: Down/UP connector switches — **not used on Galaga** (2-way)
- IDC 1-10, 13, 15-17, 24-28, 33, 34: not traced, probably unused (shared
  board: Pac-Man 4-way stick and Space Invaders use some of these)
- **No +12 V / +5 V on the ribbon** — the deck is passive switches only.
  Power rails seen on decks (LED-button kits) must arrive by a separate
  path. Consequence for the rebuild: **carrier takes 12 V straight from the
  brick** (as designed) and makes its own 5 V.

### Physical condition (deck)

- 2026-12-07, after the first few games (Victor, Billy, Terence): the
  direction stick feels a bit sticky. Electrical directions verified correct,
  so the cause is mechanical — shaft/bushing friction, gummy factory grease,
  or the microswitches. Follow-up: clean the shaft, re-lube with silicone
  spray (not WD-40 on plastic), inspect the dust cover and microswitch
  actuators; if it stays sticky, budget a replacement 2-way stick.

### Open items (close these on the bench)

1. **Pin-1 orientation of CON1** — critical: if flipped, all numbers mirror.
   Confirm against the ribbon's red stripe / connector triangle mark.
2. ~~Left vs Right: tilt the stick left/right while beeping IDC 21/22 to
   connector 5 pin 1/3.~~ Done — verified in game on the actual machine
   2026-12-07 by Victor, Billy and Terence: IDC 21 = Left, IDC 22 = Right,
   matching `joy_n[0]`/`joy_n[1]`. Same session confirmed FIRE and
   START 1P in game.
2. VOL positions: with the switch on MED both IDC 37 and 38 should be open
   (confirmed). Check LOW and HIGH: exactly one of IDC 37/38 should ground in
   each position — record which, to resolve the A/B = LOW/HIGH assignment.
4. Grounds: beep IDC 29-32 to IDC 14.

### 9K mapping (draft)

- Switch lines (11, 12, 21, 22, 23) -> 9K GPIO, 3.3 V, internal + external
  10 k pull-up, switch closes to GND (14/18) -> GND.
- START 2P and both volume-switch lines reach the FPGA. The middle volume position opens both contacts. Identify the LOW and HIGH contacts on the deck during bring-up.
- Speaker pair (39/40) is not connected on the 2-layer carrier. Audio is HDMI-only.
- The cabinet rocker is wired separately in the external power harness. J4 pins 35 and 36 are unused on the carrier.
- Galaga game needs: LEFT/RIGHT + FIRE + START 1P. Everything else is bonus.

<a id="section-controls-pin-map"></a>

## Control-to-FPGA mapping

**Technician one-page hookup sheet: [Technician pin sheet](#section-pin-sheet)** — start there for
wiring; this doc has the trace detail.

Prototype core `fpga/tn9k` (pins from `fpga/tn9k/boards/tn9k/galaga.cst`).
Cabinet ribbon pins from [Cabinet ribbon trace](#section-controls-pinout), traced 2026-12-03 by Swee Seng.
Pin numbers are FPGA package pins.

### Control to pin

| Control | IDC pin | FPGA pin | Signal | Bank | Note |
|---|---:|---:|---|---|---|
| Left | 21 | 34 | `left_n` | 3.3V | Revised carrier pending bench test |
| Right | 22 | 33 | `right_n` | 3.3V | Revised carrier pending bench test |
| FIRE | 23 | 29 | `fire_n` | 3.3V | Revised carrier pending bench test |
| START 1P | 12 | 42 | `start1_n` | 3.3V | Revised carrier pending bench test |
| START 2P | 11 | 51 | `btn_start2_n` | 3.3V | Added in RTL 2026-12-07 |
| VOL (3-pos switch) | 37 / 38 | 25 / 26 | `vol_a_n` / `vol_b_n` | 3.3V | LOW / MED / HIGH. Both lines open = MED (confirmed 2026-12-07); each extreme grounds one line — which of A/B is LOW vs HIGH unconfirmed |
| NFC coin tap | none | 57 | `nfc_coin_n` | 3.3V | One pulse per tap from the ESP32 = `NFC_COINS_PER_TAP` coins (default 1). **No auto start** — press START 1P/2P to play |
| Ground | 14, 18 | board GND | - | - | 29-32 probable, unchecked |
| Power rocker | 35, 36 | — | — | — | External rocker wiring; both carrier pads are NC |
| Speaker | 39, 40 | — | — | — | Not connected on the carrier |

Onboard buttons: **S2** = auto Insert Coin + Start 1P; **S1** = soft reset
(also re-latches the DIP banks). Two 8-way DIP banks (16 switches) sit on
direct FPGA pins (SWB = core dip_a, SWA = core dip_b); audio is HDMI-only.

### All prototype pins

| Signal | Pin | Bank | Function |
|---|---|---|---|
| `clk` | 52 | 3.3V | 27 MHz oscillator |
| `btn_s1_n` | 4 | 1.8V | Onboard S1: soft reset (re-latches DIP banks) |
| `btn_s2_n` | 3 | 1.8V | Onboard S2: auto coin + Start 1P |
| `left_n` / `right_n` / `fire_n` / `start1_n` | 34, 33, 29, 42 | 3.3V | Left, Right, Fire, Start 1P |
| `coin1_n` | 50 | 3.3V | Spare bench Coin 1 input (the carrier has no coin switch) |
| `btn_start2_n` | 51 | 3.3V | Start 2P |
| `vol_a_n` / `vol_b_n` | 25 / 26 | 3.3V | VOL 3-position switch lines A/B (LOW/MED/HIGH) |
| `nfc_coin_n` | 57 | 3.3V | Coin 1 pulse from the ESP32 |
| `swb_n[0..7]` | 63, 38, 37, 36, 39, 27, 28, 30 | 3.3V | SWB 1–8, RTL bank `dip_a` = original **DIPSW B**: difficulty, demo sound, freeze, rack test, cabinet — see [DIP switch settings](#section-dip-switches) |
| `swa_n[0..7]` | 77, 76, 40, 35, 41, 53, 48, 49 | 3.3V | SWA 1–8, RTL bank `dip_b` = original **DIPSW A**: coinage, bonus life, lives — see [DIP switch settings](#section-dip-switches) |
| `save_scl` / `save_sda` | 32 / 31 | 3.3V | U4 EEPROM (4.7 kΩ pull-ups R56/R57). No score save yet. |
| `led_n[0..5]` | 10, 11, 13, 14, 15, 16 | 1.8V | PLL lock, Left, Right, Fire, Coin/Start, heartbeat (active-low) |
| `hdmi_clk_p/n` | 69 / 68 | 3.3V | TMDS clock |
| `hdmi_data_p/n[0..2]` | 71/70, 73/72, 75/74 | 3.3V | TMDS data 0, 1, 2 |

### Wiring

Each switch goes between its GPIO and GND; the inputs are active-low with
internal pull-ups. Do not connect the 1.8 V pins (S1, S2, LEDs) to the cabinet.
Left, Right, FIRE and START 1P all verified in game on the actual machine
2026-12-07 by Victor, Billy and Terence on the earlier bench wiring
(pins 48/49/31/32). The routed carrier uses the split ports
`left_n`/`right_n`/`fire_n`/`start1_n` on pins 34/33/29/42.
START 2P, VOL, NFC and the DIP banks are
wired on the carrier and unverified on the bench — run a Gowin build and check the Sipeed
bit-map before wiring them.

<a id="section-dip-switches"></a>

## DIP switch settings

Fit two classic arcade-style switch banks at SWB and SWA. Each Hroparts DS-08RP has eight raised red-housing slide switches in a 16-pin through-hole footprint, with 2.54 mm pin pitch and 7.62 mm between rows. Both banks use the same part. [LCSC ordering code C458084](https://www.lcsc.com/product-detail/C458084.html)

What each of the 16 physical switches does in the TN9K core. Settings and
values match the original Galaga board, sourced from the MAME
`src/mame/namco/galaga.cpp` driver (`INPUT_PORTS_START(galaga)`, DSWA/DSWB
blocks with `PORT_DIPLOCATION`). The game reads both banks through the 06xx
mux at addresses 0xD000–0xD007: address *n* returns bit *n* of bank A
(data bit 0) and bit *n* of bank B (data bit 1).

### Naming warning: RTL port vs original bank

The RTL port names are **swapped** relative to the original board silk
(matching the FPGA core the port names came from):

| RTL port / pins | Original board bank | Contains |
|---|---|---|
| `swa_n[0..7]` → `dip_b` — pins 77, 76, 40, 35, 41, 53, 48, 49 | **DIPSW A** | Coinage, bonus life, lives |
| `swb_n[0..7]` → `dip_a` — pins 63, 38, 37, 36, 39, 27, 28, 30 | **DIPSW B** | Difficulty, demo sounds, freeze, rack test, cabinet |

Switch 1 of a bank = bit 0, switch 8 = bit 7. Physical convention for the
prototype: switch **ON** closes to GND and reads as bit = 1. Values are
latched at power-on / soft reset (S1).

### DIPSW A (RTL `dip_b`) — Coinage, bonus life, lives

#### Switches 1–3: Coinage

| Sw 1 | Sw 2 | Sw 3 | Coins per play |
|---|---|---|---|
| off | off | off | **Free play** |
| on | off | off | 2 coins → 3 plays |
| off | on | off | 3 coins → 1 play |
| on | on | off | 1 coin → 2 plays |
| off | off | on | 4 coins → 1 play |
| on | off | on | 1 coin → 3 plays |
| off | on | on | 2 coins → 1 play |
| on | on | on | 1 coin → 1 play ← factory |

#### SWA positions 4–6 — bonus fighters

Read the switch positions in order 4, 5, 6. K means 1,000 points. In the last two columns, a plus sign gives the repeating interval after the second award.

| 4 | 5 | 6 | Starting with 2–4 fighters | Starting with 5 fighters |
|---|---|---|---|---|
| OFF | OFF | OFF | None | None |
| OFF | OFF | ON | 20K, 60K, +60K | 30K, 100K, +100K |
| OFF | ON | OFF | 20K, 70K, +70K | 30K, 120K, +120K |
| OFF | ON | ON | 20K, 80K, +80K | 30K, 150K, +150K |
| ON | OFF | OFF | 30K, 100K, +100K | 30K and 100K only |
| ON | OFF | ON | 30K, 120K, +120K | 30K and 120K only |
| ON | ON | OFF | 20K and 60K only | 30K and 150K only |
| ON | ON | ON | 30K and 80K only | 30K only |

#### Switches 7–8: Starting fighters

| Sw 7 | Sw 8 | Fighters |
|---|---|---|
| off | off | 2 |
| on | off | 4 |
| off | on | 3 ← factory |
| on | on | 5 |

### DIPSW B (RTL `dip_a`) — Difficulty, sound, test modes, cabinet

| Switch | Bit | Pin | Setting | off | on |
|---|---|---|---|---|---|
| 1 + 2 | 0–1 | 63, 38 | Difficulty | off+off = **Medium** ← factory | on+off = Hard, off+on = Hardest, on+on = Easy |
| 3 | 2 | 37 | unused | — | — |
| 4 | 3 | 36 | Demo (attract) sound | **sound on** ← factory | sound off |
| 5 | 4 | 39 | Freeze (test: freezes gameplay) | screen freezes | **normal** ← factory |
| 6 | 5 | 27 | Rack test (service screens) | rack test screens | **normal** ← factory |
| 7 | 6 | 28 | unused | — | — |
| 8 | 7 | 30 | Cabinet type | cocktail mode | **upright** ← factory |

Keep switch 8 **on** (upright): the prototype has no P2 controls wired, and
cocktail mode flips the screen for a second player.

### Factory-default sticker summary

| Bank | Switches ON | Meaning |
|---|---|---|
| **A** (RTL `dip_b`) | 1, 2, 3, 5, 8 | 1 coin 1 play · bonus 20K/70K/70K · 3 fighters |
| **B** (RTL `dip_a`) | 3, 5, 6, 7, 8 | Medium · demo sound on · normal · upright |

These two ON-patterns produce exactly the `dip_b = 8'h97` / `dip_a = 8'hF4`
values the core shipped with.

### For the NFC deployment

Set SWA switches 1, 2 and 3 ON for one coin per credit. With the default RTL, one ESP32 pulse then earns one credit. Other coinage settings apply the ratios in the table above. With all three switches OFF, free play allows starts without a tap.

### Free play credit reporting

- `fpga/tn9k/rtl/galaga_core.sv` asserts `dip_free_play = (dip_b[2:0] == 3'd0)`.
- `fpga/tn9k/rtl/galaga_io_06xx.sv` also enables free play when the main CPU configures the 51xx with `0` coins per credit. In free play the credit byte normally reads `0xA0` (100). An accepted start reports `0x99` for 1P or `0x98` for 2P for one read so the ROM sees the credit decrease. The next read returns `0xA0`.
- To run free play from the switches, set SWA switches 1, 2 and 3 OFF (`dip_b = 8'h90`) and latch them with S1 or a power cycle. To run paid credits from the NFC reader, leave them ON (1 coin 1 play, `8'h97` factory default).

<a id="section-display"></a>

## Display setup

### Current monitor

The Tang Nano 9K drives a standalone HDMI LCD monitor directly. The 720p
build centers an 864 × 672 game image in a 1280 × 720 frame at 60 Hz.
The viewport uses 3× scaling, scanlines and a glow filter. The cabinet
uses a portrait monitor orientation. HDMI carries 48 kHz, 16-bit stereo
PCM with the same game mix on both channels.

The 720p CRT build was played on hardware during the S2 audio check.
Check the intended cabinet monitor before mounting it. See the
[FPGA notes](../fpga/tn9k/README.md#architecture) for timing and the
[board checks](programming.md#4-post-flash-hardware-verification).

### Original panel and driver kit

The [HDMI-to-LVDS kit](../photos/driver-board-kit.png) failed the bench
test with the original panel. The project retired the scaler and its
audio extraction path. The following identification details are retained
for the [original cabinet](#section-original-hardware).

Label on back: **M170ETN01 1**, barcode date code `Gi201809`, "MADE IN CHINA",
"LIGHT GUIDE: PMMA".

- Panel: **AUO (AU Optronics) M170ETN01.1** (datasheet in
  [panel PDF](datasheets/M170ETN01.1.pdf), 32 pp.)
- Size: 17.0" a-Si TFT-LCD, TN normally white
- Resolution: **1280 (RGB) x 1024 (SXGA)**, 5:4 aspect
- Colors: 16.7M (6-bit + Hi-FRC), driven as 8-bit LVDS
- Interface: **dual-channel (odd/even) 8-bit LVDS**, **30-pin 1.0 mm**
  connector; panel power **5.0 V typ** on the LVDS connector
- Backlight: **WLED**, separate **6-pin** backlight connector, no integrated
  driver (external constant-current driver required), 250 cd/m2, 30k hours
- Active area 337.92 x 270.34 mm; outline 358.5 x 296.5 mm; 0-50 C

Context: the machine is an **Arcade1Up Galaga** home cabinet (3/4-scale
replica, 2018 date code). The panel is mounted **rotated 90 deg (portrait)**
for vertical games like Galaga.

### Cabinet audio check

Play game audio over HDMI during the monitor bench test. The 2-layer carrier has no speaker output, so the display must play the HDMI audio.

<a id="section-nfc-coin"></a>

## NFC tokens

Status: **proposed / under consideration** — replace the coin button with a
physical NFC "coin" tap, for the public-deployment version of the machine.

### The idea

Players don't press a coin button — they tap a physical arcade token on the
cabinet. Tokens are custom: a 3D-printed coin-sized shell with an NFC sticker
(NTAG213/215-class, 13.56 MHz) embedded inside.

- One accepted tap sends one coin pulse. At one coin per play, this earns one credit.
- Three-credit tokens are a proposed ESP32 firmware option. At one coin per play they would require three spaced pulses.
- Venue controls token issuance — no payment handling in the machine itself

### Tag administration

Players tap a tag on the cabinet reader. An administrator uses the web UI to select an individual tag, see its current status and activate or deactivate it. When a player presents a tag, the ESP32 checks its status before driving J5. An active tag produces one Coin 1 pulse. For an unknown or inactive tag, J5 stays idle.

Changing a tag in the web UI does not issue a coin. If the tag is already on the reader, lift it and tap again for the new status to take effect. Deactivation affects future taps and leaves credits already on the game intact.

### Why it fits this machine

- Authentic physical interaction (insert coin!) without coin mechs or the
  fragile Arcade1Up coin buttons
- Perfect community/education feature: token design (CAD + print), reader
  wiring, and FPGA protocol work are all learnable, small-scope tasks
- The administrator can deactivate a lost token while other tokens remain usable.

### Reader and carrier interface

Mount the PN532 and ESP32 together near the tap surface. The ESP32 hosts the local I²C bus, reads the token and drives one open-drain output to carrier J5. Choose a reader breakout whose SDA and SCL pull-ups are compatible with the ESP32's 3.3 V pins.

| J5 pad | Carrier net | Reader-side connection |
|---|---|---|
| 1 | TAP_IN | Open-drain tap output, released during reset. R16 is the 330 Ω series resistor. The FPGA input supplies the pull-up. |
| 2 | NC | Reserved |
| 3 | V3V3 | Optional module supply from the Tang. Verify combined MCU and active-reader current against available regulator capacity. Leave this pad open if using a separate regulator. |
| 4 | GND | Common signal return |

The FPGA receives the pulse at J3 pad 22 (FPGA package pin 57). For each accepted tap, the ESP32 pulls J5 pin 1 low for 50 ms, then releases it for at least 100 ms before another pulse (default one-coin setting). Keep the pin released at boot and while idle. Wait for tag removal before accepting the same tag again. A sustained low triggers once. The existing RTL maps each accepted pulse to `NFC_COINS_PER_TAP` coin events (default 1). The player presses START separately. Different token values will require a reader firmware policy for generating distinct credit events.

### Open questions

- Select the ESP32 module and PN532 breakout, then measure their combined active current.
- Token shell design: 3D-print in two halves with sticker sandwiched; print
  color codes the 1-game vs 3-game tokens
- Bench-test removal detection and the pulse timing against the FPGA debounce.
- Behavior when out of credits: game shows INSERT COIN as usual

<a id="section-findings"></a>

## Machine identification

Detail docs: [Original cabinet hardware](#section-original-hardware) (stock electronics + controls),
[Display setup](#section-display) (current monitor, original panel datasheet), `machine-id-checklist.md`.

### Machine (Phase 1: identified)

- **Arcade1Up "Galaga" home arcade cabinet** (3/4-scale replica cabinet),
  date code 2018 (panel label `Gi201809`). Swee Seng's "all1up arcade".
- Not an original 1981 Namco/Midway cabinet, so no original arcade PCB,
  CRT monitor, or coin mechs are inside. The stock internals are Arcade1Up's
  licensed game board (ARM-based, emulation) + 17" LCD + switch-wired
  controls on a control-deck PCB.

### What this means for the rebuild

| Original cab assumption | Actual (Arcade1Up) |
|---|---|
| 19" 15.7 kHz CRT | 17" LCD, AUO M170ETN01.1, 1280x1024 dual-channel LVDS |
| Namco board, ROMs on EPROMs | ARM game board; ROMs = licensed firmware blob |
| Real coin mechs | Arcade1Up coin buttons / free play |
| 2-way joystick + fire + start | Arcade1Up joystick + buttons on stock harness |

- Dead machine most likely = dead stock game board or power supply.
- Rebuild path: replace stock board with **Tang Nano 9K FPGA core** (HDMI out)
  -> standalone HDMI LCD monitor. The original panel and its failed
  HDMI-to-LVDS driver kit are retired. Stock controls are re-used via the
  carrier board ([Carrier board](#section-adapter-pcb)).
- ROM policy: public repo, so no ROMs committed. Core loads user-provided
  ROM files (standard practice for open-source FPGA arcade cores).

### Stock board observations (`photos/stock-board-top-cropped.png`, original in `photos/stock-board-top.png`)

All-in-one Arcade1Up board (game SoC + power + I/O), replaced wholesale by the
Tang Nano 9K. Visible on the top side:

- DC barrel jack: external brick input; nearby a buck/regulator section
  (10 uH inductor "100", electrolytics, SOIC regulators) making the
  low-voltage rails
- Black wire jumper from near the DC jack toward the top edge — factory bodge
  or an earlier repair attempt; ask Swee Seng
- Long dual-row header (CON8, top edge in the landscape crop) — likely the
  control-deck / speaker interface
- Right edge: tall pin header — likely the LVDS/backlight feed to the panel
- Large unmarked square QFP = game SoC; smaller QFP mid-board (U17);
  SOIC + QFN parts right side (SPI flash / audio amp, unmarked from this angle)

Useful to harvest even though the board is dead: connector pinouts for the
control harness and panel feed, so cabinet wiring can be reused.

### Still to capture (photos by Swee Seng)

1. Stock board **solder side** + close-ups of chip markings (flash, SoC)
2. **The power brick label** (output volts/amps — decides whether the stock
   brick can run monitor + 9K) + silkscreen near the DC jack
3. Failure symptoms of the stock board (no power? boot loop? no video?)

Done: cabinet front (`photos/cabinet-front-full.png`), control panel
(`photos/control-panel-top.png` — 2-way stick, FIRE, 2x start, VOL+/VOL-,
OFF/ON switch), panel front/back (`photos/panel-front.png`,
`photos/panel-back-label-2.png`), **control trace session completed by
Swee Seng 2026-12-03 — 18/40 pins mapped** ([Cabinet ribbon trace](#section-controls-pinout)).

### Reference: original Namco Galaga (1981) hardware (for the FPGA core)

- CPU: **3x Z80 @ 3.072 MHz** (main + motion sub-CPU + sound), XTAL 18.432 MHz
- Video: raster 288x224 native (rotated in cab = 224x288 portrait), 60.606 Hz, pixel clock 6.144 MHz
- Namco customs: 06xx, 07xx, 08xx, 51xx (I/O), 54xx (explosion sound); video 02xx/04xx/05xx (starfield); 3-voice WSG
- Controls: 2-way joystick + fire button + start button

Source: MAME `galaga.cpp` — full attributions in [Sources and attributions](#section-references).

<a id="section-original-hardware"></a>

## Original cabinet hardware

Community-documented architecture of the stock electronics, plus what we can
reuse. Verified facts vs assumptions are marked.

### System architecture (stock)

```
12V brick (barrel jack)
   |
   v
Main board (photos/stock-board-top.png)
   |- buck regulators -> low-voltage rails for SoC, panel power
   |- ARM SoC (unmarked QFP) + flash: licensed Galaga/Galaxian emu
   |- LVDS + panel power -> 17" panel (dual-channel LVDS, 30-pin)
   |- ribbon -> Control deck PCB (inside control panel)
   |            |- joystick: 2x 4-pin plugs (8 wires)
   |            |- buttons: 2-pin plugs each (3 buttons on Galaga deck)
   |            |- speaker wiring (amp on main board)
   |            |- 12V/5V rails available on deck (LED button kits)
```

- The Gen 1 cab uses a separate **control deck PCB** inside the control panel;
  it is a known spare part ("Galaga Control Deck & PCB"). Failures of either
  the main board or the deck kill the machine; ours' main board is dead.
- Stock joystick wiring: **2-way, left/right only (confirmed)** — expected
  one 4-pin plug carrying the LEFT and RIGHT switch pairs. The trace session
  confirms the exact plug count.
- Stock buttons: **2-pin connectors** each (switch + common). Galaga deck has
  3 buttons (FIRE, START 1P and START 2P).
- Speakers: audio runs through the deck; common mod = cut a yellow speaker
  wire and insert a pot, so speaker-level audio is available at the deck.
- LED button upgrade kits ship a **12 V -> 5 V board + power splitter**,
  which supplies the LEDs separately from the passive J4 ribbon.
- Main board CON8 (left header, ~40 pin) + right header: **no public pinout
  existed — traced by Tang Swee Seng, 2026-12-03, first public documentation**.
  Result: 18/40 pins mapped — 2 starts (11/12), FIRE (23), L/R (21/22),
  VOL +/- (37/38), power switch (35/36), speaker (39/40), grounds
  (14, 18, 29-32); no power rails on the ribbon. Canonical map:
  [Cabinet ribbon trace](#section-controls-pinout); raw log: `docs/controls-pinout-trace-log.md`.
  Panel LVDS is NOT on this ribbon (separate header on the board).

### How the stock controls are read

Simple switch-to-common closures (no USB, no matrix on Gen 1 Galaga). The main
board/SoC scans GPIO. That means **any replacement can just read the same
switches directly** — the Tang Nano 9K GPIO (3.3 V, internal pull-ups) can
read every control with a small adapter: switch -> 9K pin, common -> 9K GND.

### Redesign implications (Tang Nano 9K)

| Stock subsystem | Replacement plan |
|---|---|
| Main board SoC + flash | 9K core (ROMs user-provided) |
| Video to display | 9K HDMI -> standalone HDMI LCD monitor (original panel and HDMI-to-LVDS kit retired) |
| Control deck ribbon | 40-pin adapter PCB ([Carrier board](#section-adapter-pcb)) keeps the stock connector: 9K GPIO reads switches (pull-up + debounce) |
| Speaker/audio | HDMI audio only on the 2-layer carrier (no amplifier, no I²S, J4 pins 39/40 open). |
| 12 V brick | Keep; powers the HDMI monitor. The carrier takes 5 V from USB-C. |

Tracing procedure for whoever has the cab (Swee Seng):
1. Unplug the deck ribbon; with a multimeter in continuity mode, map each
   white plug pin on the deck to the ribbon pins (photo each plug + wire colors).
2. Joystick: each 4-pin plug = 2 directions; find the shared common per plug
   (beep between two pins -> those are common; the others are U/D/L/R switches).
3. Buttons: 2-pin = trivial; note wire color per button.
4. Record on `docs/controls-trace-form.md`; transcribe results to
   [Cabinet ribbon trace](#section-controls-pinout).

### Useful context links (research, Dec 2026)

- r/Arcade1Up: joystick has 2x 4-pin plugs, buttons 2-pin, "keep pairs
  (Up/Down/Left/Right) together" when rewiring to USB encoders
- DIY Retro Arcade / DIY Arcade: Galaga "LED Control Deck Upgrade Kit"
  (3x LED buttons, 12V splitter, 12V->5V board) — confirms deck rails
- WorthPoint/Reddit: "Galaga Control Deck & PCB Replacement" — deck is a
  replaceable Gen 1 part incl. ribbon cable
- BILT: official Arcade1Up interactive instructions incl. Galaga/Galaxian cab

<a id="section-easyeda-mcp"></a>

## EasyEDA project workflow

What the team uses to design the carrier board ([Carrier board](#section-adapter-pcb)), and
how AI agents (OpenCode etc.) drive it. Set up on Terence Ang's machine
2026-12-07.

### The tool: EasyEDA Pro **desktop client** — nothing else

| Rule | Why |
|---|---|
| Use **EasyEDA Pro** (not Std, not the web editor) | The CLI, bridge service, and MCP server only exist in the Pro desktop client |
| Version **4.1.70 or newer** | Older clients have no `easyeda-pro` CLI. We run **4.1.126** |
| The **editor must be running and logged in** while an agent works | The CLI drives a live editor window through a local bridge; with the editor closed there is nothing to drive |

Download: <https://easyeda.com/page/download> →
`easyeda-pro-windows-x64-<version>.exe` (Linux zip / Mac zip also available).
The installer adds itself to `PATH` as `easyeda-pro`; on this machine it
lives at `C:\Program Files\EasyEDA-Pro\easyeda-pro.exe`.

### Verify your install

```powershell
easyeda-pro doctor
```

Expect `"ok":true` with a `bridgeVersion` that matches the client version
and `"connected":true` (editor running). If `connected` is false, start the
EasyEDA Pro editor and log in, then run doctor again.

### The MCP server (official, built in)

The same `easyeda-pro` executable **is** the MCP server — no npm packages,
no third-party bridges:

```
easyeda-pro --mcp stdio      # what our OpenCode config uses
easyeda-pro --mcp http --port 3030 --token <token>   # network mode; always set a token
```

#### OpenCode config (already applied on Terence's machine)

`%USERPROFILE%\.config\opencode\opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "easyeda": {
      "type": "local",
      "command": ["C:\\Program Files\\EasyEDA-Pro\\easyeda-pro.exe", "--mcp", "stdio"],
      "enabled": true
    }
  }
}
```

Restart OpenCode after changing this; the `easyeda` MCP tools then appear in
the session.

### Using it from an agent

1. Start the EasyEDA Pro editor and log in.
2. In OpenCode, ask for the carrier-board work; the agent drives the editor
   through the MCP tools.
3. Agents should follow the official CLI-for-AI guide —
   <https://prodocs.easyeda.com/docs/cli-for-ai.md> — and look up APIs with
   `easyeda-pro doc api` instead of guessing.
4. Every response has a top-level `ok`; agents must check it and inspect
   `value` before continuing.
5. Typical carrier workflow: create project → draw schematic (block diagram
   in [Carrier board](#section-adapter-pcb)) → layout → DRC → export Gerbers/BOM → JLCPCB
   order.

### What the agent gets access to

The extension API surface: project/document management, schematic
primitives and netlists, PCB placement/routing/pours, DRC and DFM checks,
and manufacturing-file export (`PCB_ManufactureData`,
`PCB_Dfm`, `SCH_Drc`, … — see the API reference at
<https://prodocs.easyeda.com/en/api/reference/pro-api.html>).

### Ground rules for the carrier design

- Keep the ribbon inputs (330 Ω series resistance per input) **human-reviewed** — treat any
  agent-driven autorouting as a suggestion layer only.
- Route per the pin allocation in [Technician pin sheet](#section-pin-sheet) /
  `fpga/tn9k/boards/tn9k/galaga.cst` — new FPGA pins are unverified until a
  Gowin build passes, so expect pin swaps; keep the EasyEDA schematic in
  sync with the CST when that happens.
- Never send the 1.8 V bank (S1/S2/LEDs) anywhere near the ribbon.
- HTTP MCP mode (`--mcp http`) must always carry `--token`; never expose the
  editor port without one.

### Third-party alternatives (not used by the team)

Community bridges exist (EasyEDA-MCP by SrijanCherupally, jlc-mcp, etc.)
with extras like live JLCPCB stock checks. We standardize on the **official
built-in MCP** so every contributor runs the same supported toolchain. If a
stock-check workflow is ever needed, revisit then.

<a id="section-project-board"></a>

## GitHub project board

**Board is live: https://github.com/orgs/EDR2-Botiq/projects/1**

- Name: "Galaga rebuild" (org-level, board layout)
- Status field: Backlog / In progress / In review / Done
- Phase field: ID / Display / FPGA core / Integration / Docs
- All 14 starter issues created in the repo and linked as cards, each with
  its Phase set (issues #1-#14)

The reference below documents the setup used, for recreating on a new org.

### How to create (by an org admin)

1. github.com/orgs/EDR2-Botiq/projects -> **New project**
2. Name: **"Galaga rebuild"**; type: **Board** (kanban) with a Table view
   alongside
3. Link repository: this repo (and optionally TN9K_HDMI for the HDMI work)
4. Custom field **Phase** (single select): `ID` / `Display` / `FPGA core` /
   `Integration` / `Docs`
5. Standard workflow columns: **Backlog / In progress / In review / Done**

### Original starter issues

These titles record the original board setup. The [project TODO checklist](#section-roadmap) maps all 14 issues to the current design and remaining work.

| Issue title | Labels | Phase |
|-------------|--------|-------|
| Driver board bench test on arrival (panel works? timings accepted?) | `help wanted`, `hardware` | Display |
| Power brick label photo + rating check | `help wanted`, `hardware` | ID |
| Control trace session (`docs/controls-trace-form.md`) | `help wanted` | ID |
| Create EasyEDA project + schematic for carrier | `good first issue`, `pcb` | Integration |
| Carrier v0.9 breakout gerbers to JLCPCB | `pcb` | Integration |
| 9K pin assignment from official bit-map | `fpga` | FPGA core |
| HDMI output at 1280x1024@60 (reuse TN9K_HDMI) | `fpga` | FPGA core |
| Z80 CPU core selection/integration (3 instances) | `fpga` | FPGA core |
| Video module: 288x224 raster + 90-deg rotation + x4 scale | `fpga` | FPGA core |
| Namco customs: 51xx I/O re-implementation | `fpga` | FPGA core |
| Namco 54xx explosion generator (discrete model) | `fpga` | FPGA core |
| Starfield 05xx + WSG audio + HDMI audio | `fpga` | FPGA core |
| Cabinet: shelf mount + wiring plan | `woodwork` | Integration |
| Artwork: original marquee/side art proposals | `art` | Integration |

### Labels to create

`fpga` `pcb` `hardware` `woodwork` `art` `docs` + GitHub defaults
(`good first issue`, `help wanted`) — these two also help contributors find us.

### Notes

- Keep the roadmap table in README as the high-level view; the board is the
  working view. Both use the same phase names.
- Columns map to CONTRIBUTING rules: nothing merges without lead review, so
  "In review" = PR open.

<a id="section-chronology"></a>

## Build chronology

Timeline of the EDR2 Galaga rebuild. Newest at the bottom. Artifacts link to
docs/photos where they live in the repo.

| # | Date | Event |
|---|------|-------|
| 1 | 2026-12 | Project kickoff. Repo scaffolded: README, CONTRIBUTING, docs layout. Team: Tang Swee Seng (lead), Terence Ang (support). Host: EDR2 GitHub, public repo. |
| 2 | 2026-12-02 | **Machine identified** (phase 1 done): panel label photo from Swee Seng → Arcade1Up "Galaga" home cabinet, 2018 (date code `Gi201809`). Not an original Namco cab. → [Machine identification](#section-findings) |
| 3 | 2026-12-02 | **Display identified** (phase 2 done): AUO M170ETN01.1 17" 1280x1024 panel (initially misread as Innolux; datasheet corrected the maker). Datasheet saved to `docs/datasheets/`. → [Display setup](#section-display) |
| 4 | 2026-12-02 | Direct-LVDS feasibility checked for larger Tang boards (Nano 20K, Primer 25K): not practical (I/O limits / MIPI pins not exposed). **Decision: 9K + HDMI→LVDS driver board.** → [Display setup](#section-display) |
| 5 | 2026-12-02 | **HDMI→LVDS driver board kit ordered** by Swee Seng: ¥36.80 Taobao kit marketed specifically for M170ETN01.1 (HDMI+VGA scaler, built-in WLED constant-current driver, panel-matched cable). Awaiting delivery; bench test on arrival. |
| 5a | 2026-12-02 | **Tang Nano 9K ordered** by Terence Ang. On arrival: install Gowin EDA, run blink + TN9K_HDMI examples (roadmap 3.1), confirm onboard HDMI output before anything else. |
| 6 | 2026-12-02 | **Dead main board photo** received, rotated/cropped into `photos/stock-board-top-cropped.png`; stock-board observations logged. → [Machine identification](#section-findings), [Original cabinet hardware](#section-original-hardware) |
| 7 | 2026-12-02 | Hardware research: Arcade1Up Gen1 architecture (main board + control deck + switch wiring); panel interface facts (dual-channel LVDS, 30-pin, 5 V, WLED 6-pin); **no public pinout exists for the 40-pin deck ribbon** — we document it first. → [Original cabinet hardware](#section-original-hardware), [Sources and attributions](#section-references) |
| 8 | 2026-12-02 | **Carrier board concept adopted**: replace the dead main board 1:1 with a mountable PCB holding the 9K, 40-pin IDC header, power (LM2596-5.0 buck from the original 12 V brick), audio (I2S → PCM5102 → analog volume pot → PAM8403). → [Carrier board](#section-adapter-pcb) |
| 9 | 2026-12-02 | Ribbon connector identified from photo: **40-pin (2x20) 2.54 mm keyed IDC**. 9K pin budget verified: ~16 of ~35 GPIO used. → [Carrier board](#section-adapter-pcb) |
| 10 | 2026-12-02 | Trace worksheet + connector diagram created for the field session: `docs/controls-trace-form.md`, `docs/img/idc40-pinout.svg`, guess table in [Cabinet ribbon trace](#section-controls-pinout). |
| 11 | 2026-12-02 | Pre-commit review + fact-check against the MAME `galaga.cpp` driver source: corrected CPU count (3x Z80, not 2x), corrected Namco customs list (no 58xx in Galaga; 06xx/07xx/08xx/51xx/54xx + video 02xx/04xx/05xx), raster note (native 288x224, rotated in cab), refresh 60.606 Hz. Sources committed in [Sources and attributions](#section-references). Git initialized. |
| 12 | 2026-12-02 | **GitHub Project created**: "Galaga rebuild" at github.com/orgs/EDR2-Botiq/projects/1 — Status + Phase fields, 6 labels, 14 starter issues (#1-#14) opened and linked as cards with phases. |
| 13 | 2026-12-03 | **Control trace completed** by Swee Seng: 18/40 ribbon pins mapped (2 starts, FIRE, L/R stick, VOL+/-, power switch, speaker, 6 grounds) — raw log `docs/controls-pinout-trace-log.md`, canonical map [Cabinet ribbon trace](#section-controls-pinout). Key finding: no power rails on the ribbon; deck is passive switches. 4 small bench items remain. |
| 14 | 2026-12-03 | **NFC coin insert proposed** (Swee Seng/Terence idea): tap-to-play NFC tokens — 3D-printed shells with embedded stickers, 1 tap = 1 credit, special tokens = 3 credits. Concept doc [NFC tokens](#section-nfc-coin); carrier reserves a J5 reader header (~21/35 GPIO). |
| 14a | 2026-12-05 | **FPGA core prototype integrated** as `fpga/tn9k/` (from standalone TN9K-Galaga); Gowin build verified from the new location. Differs from earlier plan: 720x480p HDMI + HDMI audio, ROMs baked into BRAM. → `fpga/tn9k/README.md` |
| 14b | 2026-12-05 | **HDMI→LVDS driver board kit arrived.** It failed the bench test with the original panel; the project retired the kit and selected a standalone HDMI LCD monitor ([Display setup](#section-display)). |
| 14c | 2026-12-07 | **Controls verified in game** on the actual machine by Victor, Billy and Terence: stick directions correct (`joy_n[0]`/IDC 21 = Left, `joy_n[1]`/IDC 22 = Right), FIRE and START 1P buttons confirmed. L/R bench item closed. → [Control-to-FPGA mapping](#section-controls-pin-map), [Cabinet ribbon trace](#section-controls-pinout) |
| 14d | 2026-12-07 | **Field note:** after a few games the direction stick feels a bit sticky. Directions still register correctly, so it is mechanical (stock 2-way stick), not wiring/RTL. Follow-up: clean and silicone-lube the shaft, inspect microswitches and dust cover; replacement stick is the fallback. |
| 14e | 2026-12-07 | **Controls expansion designed into the RTL** (not yet bench-built): S2 = coin+1P / S1 = soft reset (swapped); START 2P button (pin 33); 3-position VOL switch lines on pins 34/35 (LOW/MED/HIGH decode; both open = MED confirmed, A/B = LOW/HIGH unconfirmed); **NFC coin tap input** (pin 36) — 1 tap = `NFC_COINS_PER_TAP` coins (parameter, default 1), **never auto-starts**; two 8-way **real DIP banks** on 16 pins (37-44, 45/46/47/51/27-30), latched at reset, replacing the hardcoded F4/97; **I2S output** (pins 19/20/21, 46.875 kHz 16-bit). Pin budget now ~28/35. New IO_LOCs unverified — needs a Gowin build + Sipeed bit-map check. |
| 14f | 2026-12-07 | **Audio architecture: dual path, DNP per bench.** Path 1 (primary): 9K HDMI audio → LCD driver board (extracts the embedded 48 kHz PCM) → analog → jumper → PAM8403 → speaker. Path 2 (fallback): 9K I2S (pins 19/20/21, RTL keeps driving) → PCM5102 module → SB1 solder jumper (cut = HDMI-audio only) → same PAM8403. **If HDMI audio passes the bench test the PCM5102 is not populated**. **EasyEDA Pro carrier schematic started** (`hardware/Galaga Rebuild/`): power page placed (J1 barrel, MF-RX300 PTC, SS34 reverse block, LM2596 module header, SS34 → 9K 5 V, 12 V daisy-chain out, power LED), J4 IDC40 2.54 mm THT + full 40-pin breakout headers (HB1/HB2) with all pins net-labeled, spare headers H9/H10. Toolchain: official EasyEDA Pro MCP ([EasyEDA project workflow](#section-easyeda-mcp)). |
| 14g | 2026-12-08 | **Routed carrier revision.** The 96 × 91 mm EasyEDA carrier with five plated M3 holes, a through-hole LM2596, SWA/SWB DIP banks on PCF8574 expanders, optional MAX98357A and a 3.3 V 24LC02B/P EEPROM passed schematic and PCB checks. The KiCad snapshot of this revision is available in Git history. [Current carrier](../hardware/README.md) |
| 14h | 2026-12-12 | **Control ports split and optional I/O reserved.** Replaced `joy_n[4:0]` with `left_n`/`right_n`/`fire_n`/`start1_n`/`coin1_n`; updated `Build-Galaga.ps1` to auto-detect `gw_sh.exe` and `build-galaga.tcl` to release the SSPI pins. The later carrier revision restored START 2P, VOL, the DIP banks (over I²C) and I2S on the carrier pins. |
| 14i | 2026-12-15 | **Free play, 720p60 CRT build and verified CLI flashing.** Free play now selects from the 51xx coinage or SWA switches 1–3 OFF; Gowin `V1.9.12.04` built cleanly with 0 setup/hold violations. The 720p60 HDMI build uses a 16-line buffer and CRT filter with 3× scaling and 48 kHz HDMI audio. Added `docs/programming.md` and the `tn9k-flashing` skill. |
| 14j | 2026-12-16 | **S2 sound loop fixed and confirmed on hardware.** Programmed and verified the embedded flash with the 720p CRT build; S2 during play now adds one credit and one chime. ROM simulation confirmed the saved credit could start a second game after game over. [51xx fix and regression tests](../fpga/tn9k/README.md#credit-and-audio-regression-tests) |
| 15 | 2026-12-17 | **Carrier pins synchronized with RTL; handbook consolidated.** Final carrier pin map: LEFT/RIGHT/FIRE/START 1P on 34/33/29/42, START 2P on 51, VOL on 25/26, NFC Coin 1 on 57, shared I²C on 76/77, I2S on 27/28/30 and spare `coin1_n` on 50. Folded the per-topic docs into this handbook, kept `PRD.md` and `jlcpcb-parts-audit.md`. |
| 16 | 2026-12-17 | **Pin maps follow the single-sided carrier.** J4 → resistor → J3 pad → FPGA pin → `galaga.cst` traced and matched for every control. SWA and SWB connect directly to FPGA pins 77, 76, 40, 35, 41, 53, 48, 49 and 63, 38, 37, 36, 39, 27, 28, 30. U4 uses pins 32/31. The carrier has no I²S, amplifier or speaker output. The assembly section for the earlier two-sided board is kept for reference. |

<a id="section-references"></a>

## Sources and attributions

All external facts used in this repo, with sources. Accessed 2026-12-02.

### Project host

- **EDR2-Botiq** GitHub org — "EDR², Eat, Drink, Repair and Repeat",
  Singapore; https://github.com/EDR2-Botiq ; contact@edr2.sg
- Community: https://www.facebook.com/edr2community (org also lists the
  SGHomeDIY Facebook group and https://edr2.sg)
- Prior Tang Nano 9K repos in the org (useful for the FPGA core):
  - TN9K_HDMI (SystemVerilog): https://github.com/EDR2-Botiq/TN9K_HDMI
  - TN9K_Invaders (VHDL): https://github.com/EDR2-Botiq/TN9K_Invaders

### Original Namco Galaga (1981) hardware facts

- **MAME driver source `galaga.cpp`** (MAME project, BSD-3-Clause;
  copyright-holders Nicola Salmoria et al.)
  https://github.com/mamedev/mame/blob/master/src/mame/namco/galaga.cpp
  Supports: 3x Z80 @ 3.072 MHz (18.432 MHz master / 6), pixel clock 6.144 MHz
  (master / 3), raster 288x224 (rotated in cab), vsync 60.606060 Hz, Namco
  customs 06xx/07xx/08xx/51xx/54xx + video 00xx/02xx/04xx/05xx, 3-voice WSG,
  inputs (2-way stick, 1 fire, 1P/2P start, coin, service).
  Also the source for the DIP switch setting tables (INPUT_PORTS_START(galaga),
  DSWA/DSWB blocks with PORT_DIPLOCATION) used in [DIP switch settings](#section-dip-switches).

### Display / panel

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

### Sipeed / Gowin FPGA boards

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

#### Tang Nano 9K direct download links (also cached locally in docs/tang-nano-9k/, gitignored)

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

### Arcade1Up Gen1 Galaga (community research)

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

### Component facts (design references)

- 256-byte I²C EEPROM U4. [Microchip 24LC02B](https://www.microchip.com/en-us/product/24lc02b)

### Search notes

- No public pinout found for the Arcade1Up Gen1 main-board 40-pin deck
  ribbon (searched via DuckDuckGo, 2026-12-02; modders bypass it with USB
  encoders rather than document it). Our trace will be the reference.
- panelook.com was unreachable (captcha) — not used as a source.

### Trademarks

- *Galaga* is a trademark of Bandai Namco Entertainment Inc. This project is
  not affiliated with, endorsed by, or sponsored by Bandai Namco.
- *Arcade1Up* is a trademark of Arcade1Up GP LLC / Tastemakers LLC.
  References are nominative (identifying the hardware being rebuilt).
- We rebuild hardware the team owns; no copyrighted game ROMs are distributed
  in this repository.

<a id="section-licensing"></a>

## Licensing

| Content | License |
|---------|---------|
| FPGA RTL, carrier board design files, scripts (`fpga/`, `hardware/`; `fpga/tn9k/rtl/third_party/` keeps its own MIT notices; upstream license of the ACG525-derived core is unconfirmed) | MIT — see `LICENSE` |
| Documentation, photos, diagrams (`docs/`, `photos/`) | CC BY-SA 4.0 |
| Third-party references (panel datasheet, MAME-derived facts) | Remain property of their owners; see [Sources and attributions](#section-references) |

The proposed additional CERN Open Hardware Licence v2 (CERN-OHL-S, strongly reciprocal) remains subject to confirmation by the project lead.

No copyrighted game ROMs are distributed in this repository. *Galaga* and
*Arcade1Up* are trademarks of their respective owners, referenced
nominatively only.
