# hardware/ — carrier board design files

EasyEDA Pro design files for the deck-to-9K carrier board
(spec: `docs/adapter-pcb.md`, toolchain + agent setup: `docs/easyeda-mcp.md`).

## Layout

| Path | What lives here |
|---|---|
| `Galaga Rebuild/Galaga Rebuild.eprj3` | The **live** EasyEDA Pro project (folder project, two-way synced with the editor: editor saves land here, disk edits reload automatically). Created at the project's first save. |
| `exports/` | Versioned snapshots for people **without** EasyEDA: schematic PDF, Gerbers, BOM CSV, netlist. Refresh after every design change worth sharing. |
| `archive/` | Superseded exports (kept for the chronology, never current) |

## Rules

1. Only the current design lives at the top level — old exports go to
   `archive/` with a date prefix (`2026-12-07-`), never overwritten.
2. The `Galaga Rebuild/` folder is the single source of truth while being edited;
   `exports/` is generated from it and should be regenerable at any time.
3. Schematic pages stay modular, one page per functional block:
   power · 9K socket (J3) · deck ribbon (J4) + protection · audio (U3/U4) ·
   NFC/service extras (J5/SW1/LED1) — matching the block diagram in
   `docs/adapter-pcb.md`.
4. Anything the schematic needs from the docs (pin map, DIP settings,
   ESD/series-R rules) is referenced from `docs/`, never duplicated.
