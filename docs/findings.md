# Findings — Machine ID

Detail docs: `original-hardware.md` (stock electronics + controls),
`display.md` (panel, driver board, datasheet), `machine-id-checklist.md`.

## Machine (Phase 1: identified)

- **Arcade1Up "Galaga" home arcade cabinet** (3/4-scale replica cabinet),
  date code 2018 (panel label `Gi201809`). Swee Seng's "all1up arcade".
- Not an original 1981 Namco/Midway cabinet, so no original arcade PCB,
  CRT monitor, or coin mechs are inside. The stock internals are Arcade1Up's
  licensed game board (ARM-based, emulation) + 17" LCD + switch-wired
  controls on a control-deck PCB.

## What this means for the rebuild

| Original cab assumption | Actual (Arcade1Up) |
|---|---|
| 19" 15.7 kHz CRT | 17" LCD, AUO M170ETN01.1, 1280x1024 dual-channel LVDS |
| Namco board, ROMs on EPROMs | ARM game board; ROMs = licensed firmware blob |
| Real coin mechs | Arcade1Up coin buttons / free play |
| 2-way joystick + fire + start | Arcade1Up joystick + buttons on stock harness |

- Dead machine most likely = dead stock game board or power supply.
- Rebuild path: replace stock board with **Tang Nano 9K FPGA core** (HDMI out)
  -> HDMI-to-LVDS driver board -> existing panel. Stock controls re-used via
  the carrier board (`docs/adapter-pcb.md`).
- ROM policy: public repo, so no ROMs committed. Core loads user-provided
  ROM files (standard practice for open-source FPGA arcade cores).

## Stock board observations (`photos/stock-board-top-cropped.png`, original in `photos/stock-board-top.png`)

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

## Still to capture (photos by Swee Seng)

1. Stock board **solder side** + close-ups of chip markings (flash, SoC)
2. **The power brick label** (output volts/amps — decides whether the stock
   brick can run driver board + 9K) + silkscreen near the DC jack
3. Control trace session with the form: `docs/controls-trace-form.md`
   (deck plugs + wire colors + ribbon conductor map)
4. Failure symptoms of the stock board (no power? boot loop? no video?)

Done: cabinet front (`photos/cabinet-front-full.png`), control panel
(`photos/control-panel-top.png` — 2-way stick, FIRE, 2x start, VOL+/VOL-,
OFF/ON switch), panel front/back (`photos/panel-front.png`,
`photos/panel-back-label-2.png`).

## Reference: original Namco Galaga (1981) hardware (for the FPGA core)

- CPU: **3x Z80 @ 3.072 MHz** (main + motion sub-CPU + sound), XTAL 18.432 MHz
- Video: raster 288x224 native (rotated in cab = 224x288 portrait), 60.606 Hz, pixel clock 6.144 MHz
- Namco customs: 06xx, 07xx, 08xx, 51xx (I/O), 54xx (explosion sound); video 02xx/04xx/05xx (starfield); 3-voice WSG
- Controls: 2-way joystick + fire button + start button

Source: MAME `galaga.cpp` — full attributions in `docs/references.md`.
