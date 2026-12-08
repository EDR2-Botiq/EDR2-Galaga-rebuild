# hardware/ — carrier board design files

The [EasyEDA Pro project](<Galaga Rebuild/Galaga Rebuild.eprj3>) contains the five carrier schematic sheets and the [routed PCB](<Galaga Rebuild/pcb/EDR2 Galaga Carrier.epcb2>). The board accepts a socketed Tang Nano 9K and the stock deck harness. U1 supplies 5 V, U3 is the optional mono speaker amplifier and U4 provides 256 bytes of EEPROM. Score persistence requires a firmware update.

| Builder resource | Contents |
|---|---|
| [Carrier assembly guide](../docs/handbook.md#section-adapter-pcb) | Parts, connector polarity, standoff coordinates and power checks |
| [Parts budget](../docs/handbook.md#section-budget) | HDMI-first build and optional speaker parts |
| [Carrier TODOs](../docs/handbook.md#carrier-todos) | Fabrication, bench checks and high-score firmware |
| [Editor setup](../docs/handbook.md#section-easyeda-mcp) | EasyEDA Pro project workflow |

## Layout

Edit the source in `Galaga Rebuild/`. The release export destination is `exports/` for schematic PDFs, Gerbers, BOM and netlist. Keep superseded exports in `archive/`.

## Rules

1. Only the current design lives at the top level — old exports go to
   `archive/` with a date prefix (`2026-12-07-`), never overwritten.
2. The `Galaga Rebuild/` folder is the single source of truth while being edited;
   `exports/` is generated from it and should be regenerable at any time.
3. The schematic sheets cover power, the Tang socket, the protected deck ribbon, extras and optional audio. Use the sheet filenames in `Galaga Rebuild/sch/Carrier/` when referring to a circuit.
4. Anything the schematic needs from the docs (pin map, DIP settings,
   ESD/series-R rules) is referenced from `docs/`, never duplicated.
