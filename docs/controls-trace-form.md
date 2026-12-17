# CONTROL PIN TRACE FORM — Arcade1Up Galaga (EDR2 rebuild)

Use this blank worksheet for new measurements. The [traced pinout](handbook.md#section-controls-pinout) records the results for this cabinet.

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

Disconnect power. Photograph the plugs before unplugging the ribbon.
Find pin 1 via the
moulded triangle mark / red stripe. If neither is visible, see the note at
the bottom of the SVG diagram.

## Table 1 — plug inventory

| Plug ID | Location / what it plugs into | Pins | Wire colors | Photo taken |
|---------|-------------------------------|------|-------------|-------------|
| P1 (joystick) | joystick — LEFT + RIGHT pairs (2-way stick confirmed) | 4 | | |
| P2 | FIRE button (red) | 2 | | |
| P3 | START 1P (yellow) | 2 | | |
| P4 | START 2P (yellow) | 2 | | |
| P5 | speaker | 2 | | |
| P6 | Three-position volume switch | 3 | | |
| P7 | OFF/ON power switch | 2 | | |
| P__ | ______________________ | __ | | |
| P__ | ______________________ | __ | | |

## Table 2 — signal trace sheet

Beep from the deck plug contact through to the IDC plug contact. Write the
pin NUMBER (see diagram). Re-check every pin a second time before marking Y.

| Signal | Deck plug | Wire color | Ribbon pin # | Re-checked Y/N | Notes |
|--------|-----------|------------|--------------|----------------|-------|
| Joystick LEFT | | | | | **2-way stick — left/right only, no UP/DOWN** |
| Joystick RIGHT | | | | | **2-way stick — left/right only, no UP/DOWN** |
| Joystick common | | | | | |
| FIRE switch | | | | | P1-A |
| FIRE common | | | | | |
| START 1P switch (yellow) | | | | | |
| START 1P common | | | | | |
| START 2P switch (yellow) | | | | | |
| START 2P common | | | | | |
| VOL A | | | | | Record LOW or HIGH |
| VOL B | | | | | Record LOW or HIGH |
| VOL common | | | | | |
| Power switch A | | | | | |
| Power switch B | | | | | |

| Speaker + | | | | | |
| Speaker - | | | | | |
| GND | | | | | |
| GND | | | | | |
| GND | | | | | |

Joystick tip: **2-way confirmed — LEFT and RIGHT only, no UP/DOWN.** The
plug carries two pairs (one per direction); find the shared pin of each
pair, then tilt the stick to confirm which pair is which.

## Table 3 — anything extra found (unused / unknown pins)

| Ribbon pin # | Where it traces to | Guess | Measured (ohms / volts) |
|--------------|--------------------|-------|-------------------------|
| | | | |
| | | | |
| | | | |
| | | | |
| | | | |
| | | | |

Speaker resistance with power disconnected __________ Ω

## Sign-off

- [ ] All pins re-checked twice
- [ ] Plug photos saved to `photos/`
- [ ] Results transcribed to `docs/handbook.md#section-controls-pinout`

**Done by:** ______________
