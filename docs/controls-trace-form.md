# CONTROL PIN TRACE FORM — Arcade1Up Galaga (EDR2 rebuild)

**Technician:** ______________________ **Date:** ____________ **Tools:** multimeter (continuity + ohms), phone camera

**Connector:** 40-pin IDC (2x20, 2.54 mm). Diagram below (printable copy:
`docs/img/idc40-pinout.svg`)

![40-pin IDC connector pin numbering — odd pins on the red-stripe edge, even pins on the plain edge, key notch at center](img/idc40-pinout.svg)

```
  key ▼
 ODD :  ▲1  3  5  7  9 11 13 15 17 19 21 23 25 27 29 31 33 35 37 39
 EVEN :  2  4  6  8 10 12 14 16 18 20 22 24 26 28 30 32 34 36 38 40
        (red stripe edge)                    (plain edge)
```

**Before you start:** main board unplugged (it is dead anyway = safe).
Photograph EVERY plug before disconnecting anything. Find pin 1 via the
moulded triangle mark / red stripe. If neither is visible, see the note at
the bottom of the SVG diagram.

## Table 1 — plug inventory

| Plug ID | Location / what it plugs into | Pins | Wire colors | Photo taken |
|---------|-------------------------------|------|-------------|-------------|
| P1 (joystick) | joystick — LEFT + RIGHT pairs (2-way stick confirmed) | 4 | | |
| P2 (joystick, if present) | second plug — only if U/D switches exist under restrictor | 4? | | |
| P3 | FIRE button (red) | 2 | | |
| P4 | START 1P (yellow) | 2 | | |
| P5 | START 2P (yellow) | 2 | | |
| P6 | speaker | 2 | | |
| P7 | VOL+ / VOL- buttons | ? | | |
| P8 | OFF/ON power switch | 2? | | |
| P__ | ______________________ | __ | | |
| P__ | ______________________ | __ | | |

## Table 2 — signal trace sheet

Beep from the deck plug contact through to the IDC plug contact. Write the
pin NUMBER (see diagram). Re-check every pin a second time before marking Y.

| Signal | Deck plug | Wire color | Ribbon pin # | Re-checked Y/N | Notes |
|--------|-----------|------------|--------------|----------------|-------|
| Joystick LEFT | | | | | **2-way stick confirmed — left/right only** |
| Joystick RIGHT | | | | | **2-way stick confirmed — left/right only** |
| Joystick UP (if switches exist) | | | | | only if U/D microswitches found under restrictor |
| Joystick DOWN (if switches exist) | | | | | only if U/D microswitches found under restrictor |
| Joystick common (per plug) | | | | | |
| FIRE switch | | | | | one FIRE button visible in panel photo — verify if there are two |
| FIRE common | | | | | |
| START 1P switch (yellow) | | | | | |
| START 1P common | | | | | |
| START 2P switch (yellow) | | | | | |
| START 2P common | | | | | |
| VOL+ switch | | | | | confirmed on deck |
| VOL+ common | | | | | |
| VOL- switch | | | | | confirmed on deck |
| VOL- common | | | | | |
| Power switch OFF/ON | | | | | rocker on deck — check if it rides this ribbon |
| Speaker + | | | | | |
| Speaker - | | | | | |
| +12 V rail | | | | | |
| +5 V rail | | | | | |
| GND | | | | | |
| GND | | | | | |
| GND | | | | | |

Joystick tip: **2-way confirmed (left/right only — Swee Seng).** Each 4-pin
plug carries TWO directions; find the shared pin of each pair first. Check
whether UP/DOWN microswitches physically exist under the restrictor — if
they do, trace them as spare inputs.

## Table 3 — anything extra found (unused / unknown pins)

| Ribbon pin # | Where it traces to | Guess | Measured (ohms / volts) |
|--------------|--------------------|-------|-------------------------|
| | | | |
| | | | |
| | | | |
| | | | |
| | | | |
| | | | |

Speaker sanity check: ohms across the speaker pair should read roughly
4-8 ohm. Record: ________ ohm.

Power rails: do NOT apply power. Identify 12 V / 5 V by tracing from the
LED-kit splitter connector or deck power traces instead. If the old board
must be powered to find them, disconnect everything else first.

## Sign-off

- [ ] All pins re-checked twice
- [ ] Plug photos saved to `photos/`
- [ ] Results transcribed to `docs/controls-pinout.md`

**Done by:** ______________
