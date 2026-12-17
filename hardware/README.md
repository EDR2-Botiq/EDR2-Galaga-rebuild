# hardware/ - carrier board design files

The [EasyEDA Pro project](<Galaga Rebuild/Galaga Rebuild.eprj3>) contains the five carrier schematic sheets and the [carrier PCB](<Galaga Rebuild/pcb/EDR2 Galaga Carrier.epcb2>). The 96 × 91 mm board accepts a socketed Tang Nano 9K and the passive deck harness at J4. J4 pins 35/36 are open for the separately wired rocker. The optional speaker uses J4 pins 39/40, and the ESP32 drives Grove J5 pin 1 open-drain for Coin 1. Populate J5 for NFC play. An externally powered ESP32 uses pins 1 (signal) and 4 (ground), leaving pins 2 and 3 open. U1 supplies 5 V, U3 is the optional mono speaker amplifier and U4 provides 256 bytes of EEPROM. Score persistence requires a firmware update.

| Builder resource | Contents |
|---|---|
| [Carrier assembly guide](../docs/handbook.md#section-adapter-pcb) | Parts, connector polarity, standoff coordinates and power checks |
| [Parts budget](../docs/handbook.md#section-budget) | HDMI-first build and optional speaker parts |
| [Carrier TODOs](../docs/handbook.md#carrier-todos) | Fabrication, bench checks and high-score firmware |
| [Editor setup](../docs/handbook.md#section-easyeda-mcp) | EasyEDA Pro project workflow |

## Layout

| Path | What lives here |
|---|---|
| `Galaga Rebuild/` | The **live** EasyEDA Pro project and PCB (two-way synced with the editor) |
| `KiCad/` | KiCad snapshot of the same carrier schematic and PCB, plus the project footprint and symbol libraries |
| `Galaga-carrier-3D.png` | Rendered review image of the routed carrier |
| `Galaga Rebuild_backup/` | Dated EasyEDA project backups taken while routing |
| `exports/` (planned) | Versioned snapshots for people **without** EasyEDA: schematic PDF, Gerbers, BOM CSV, netlist |
| `archive/` (planned) | Superseded exports (kept for the chronology, never current) |

## Rules

1. Only the current design lives at the top level — old exports go to
   `archive/` with a date prefix (`2026-12-07-`), never overwritten.
2. The `Galaga Rebuild/` folder is the single source of truth while being edited;
   `exports/` is generated from it and should be regenerable at any time.
3. The schematic sheets cover power, the Tang socket, the deck ribbon, extras and optional audio. Use the sheet filenames in `Galaga Rebuild/sch/Carrier/` when referring to a circuit.
4. Anything the schematic needs from the docs (pin map, DIP settings,
   series resistor values) is referenced from `docs/`, never duplicated.
