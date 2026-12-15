# hardware/ — carrier board design files

EasyEDA Pro design files for the deck-to-9K carrier board
(spec: `docs/adapter-pcb.md`, toolchain + agent setup: `docs/easyeda-mcp.md`).

## Layout

| Path | What lives here |
|---|---|
| `Galaga Rebuild/Galaga Rebuild.eprj3` | The **live** EasyEDA Pro project (folder project, two-way synced with the editor: editor saves land here, disk edits reload automatically). Created at the project's first save. |
| `exports/` (planned) | Versioned snapshots for people **without** EasyEDA: schematic PDF, Gerbers, BOM CSV, netlist. Refresh after every design change worth sharing. |
| `archive/` (planned) | Superseded exports (kept for the chronology, never current) |

## Rules

1. Only the current design lives at the top level — old exports go to
   `archive/` with a date prefix (`2026-12-07-`), never overwritten.
2. The `Galaga Rebuild/` folder is the single source of truth while being edited;
   `exports/` is generated from it and should be regenerable at any time.
3. Keep one schematic page per functional block. The [connector schedule](../docs/adapter-pcb.md#current-carrier-schematic) identifies unused v1 audio and display components.

4. Anything the schematic needs from the docs (pin map, DIP settings,
   ESD/series-R rules) is referenced from `docs/`, never duplicated.
