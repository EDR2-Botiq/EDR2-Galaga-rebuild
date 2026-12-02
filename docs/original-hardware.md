# Original Arcade1Up Galaga hardware (Gen 1, 2018)

Community-documented architecture of the stock electronics, plus what we can
reuse. Verified facts vs assumptions are marked.

## System architecture (stock)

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
- Stock joystick wiring: the stick has **two 4-pin connectors** = 8 wires =
  4 direction microswitches, each with its own **switch + common pair**.
  **2-way movement confirmed (left/right only, per Swee Seng)** — correct
  for Galaga; UP/DOWN switches may still exist under the restrictor.
- Stock buttons: **2-pin connectors** each (switch + common). Galaga deck has
  3 buttons (2 fire + 1 start/coin per A1Up layout).
- Speakers: audio runs through the deck; common mod = cut a yellow speaker
  wire and insert a pot, so speaker-level audio is available at the deck.
- LED button upgrade kits ship a **12 V -> 5 V board + power splitter**,
  confirming 12 V and 5 V are both available on the deck harness.
- Main board CON8 (left header, ~40 pin) + right header: **no public pinout
  exists (searched Dec 2026 — modders swap to USB encoders instead of
  documenting the ribbon; Arcade1Up's own service docs just say "trace the
  wires")**. Expected on the ribbon per community data: 4 joystick switches +
  commons, 3-5 buttons (fire x2, start, volume +/-), speaker pair, 12 V + 5 V
  rails, grounds — roughly 15-20 of 40 pins used. Panel LVDS is NOT on this
  ribbon (separate header on the board). Pinout = trace with multimeter; we
  document it here first.

## How the stock controls are read

Simple switch-to-common closures (no USB, no matrix on Gen 1 Galaga). The main
board/SoC scans GPIO. That means **any replacement can just read the same
switches directly** — the Tang Nano 9K GPIO (3.3 V, internal pull-ups) can
read every control with a small adapter: switch -> 9K pin, common -> 9K GND.

## Redesign implications (Tang Nano 9K)

| Stock subsystem | Replacement plan |
|---|---|
| Main board SoC + flash | 9K core (ROMs user-provided) |
| LVDS video to panel | 9K HDMI -> HDMI-LVDS driver board -> panel |
| Control deck ribbon | 40-pin adapter PCB (`docs/adapter-pcb.md`) keeps the stock connector: 9K GPIO reads switches (pull-up + debounce), amp on adapter drives speakers |
| Speaker/audio | 9K I2S -> PCM5102 DAC -> analog volume pot -> PAM8403 amp on the carrier (decided, `docs/adapter-pcb.md`) |
| 12 V brick | Keep; feeds driver board (12 V in) + 5 V buck for 9K |

Tracing procedure for whoever has the cab (Swee Seng):
1. Unplug the deck ribbon; with a multimeter in continuity mode, map each
   white plug pin on the deck to the ribbon pins (photo each plug + wire colors).
2. Joystick: each 4-pin plug = 2 directions; find the shared common per plug
   (beep between two pins -> those are common; the others are U/D/L/R switches).
3. Buttons: 2-pin = trivial; note wire color per button.
4. Record on `docs/controls-trace-form.md`; transcribe results to
   `docs/controls-pinout.md`.

## Useful context links (research, Dec 2026)

- r/Arcade1Up: joystick has 2x 4-pin plugs, buttons 2-pin, "keep pairs
  (Up/Down/Left/Right) together" when rewiring to USB encoders
- DIY Retro Arcade / DIY Arcade: Galaga "LED Control Deck Upgrade Kit"
  (3x LED buttons, 12V splitter, 12V->5V board) — confirms deck rails
- WorthPoint/Reddit: "Galaga Control Deck & PCB Replacement" — deck is a
  replaceable Gen 1 part incl. ribbon cable
- BILT: official Arcade1Up interactive instructions incl. Galaga/Galaxian cab
