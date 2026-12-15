# GitHub Project board setup

**Board is live: https://github.com/orgs/EDR2-Botiq/projects/1**

- Name: "Galaga rebuild" (org-level, board layout)
- Status field: Backlog / In progress / In review / Done
- Phase field: ID / Display / FPGA core / Integration / Docs
- All 14 starter issues created in the repo and linked as cards, each with
  its Phase set (issues #1-#14)

The reference below documents the setup used, for recreating on a new org.

## How to create (by an org admin)

1. github.com/orgs/EDR2-Botiq/projects -> **New project**
2. Name: **"Galaga rebuild"**; type: **Board** (kanban) with a Table view
   alongside
3. Link repository: this repo (and optionally TN9K_HDMI for the HDMI work)
4. Custom field **Phase** (single select): `ID` / `Display` / `FPGA core` /
   `Integration` / `Docs`
5. Standard workflow columns: **Backlog / In progress / In review / Done**

## Original starter issues (historical)

These titles record the original plan. See the [roadmap](roadmap.md) for current hardware and open work.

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
| Starfield 05xx + WSG audio + I2S out | `fpga` | FPGA core |
| Cabinet: shelf mount + wiring plan | `woodwork` | Integration |
| Artwork: original marquee/side art proposals | `art` | Integration |

## Labels

`fpga` `pcb` `hardware` `woodwork` `art` `docs` + GitHub defaults
(`good first issue`, `help wanted`) — these two also help contributors find us.

## Notes

- Keep the roadmap table in README as the high-level view; the board is the
  working view. Both use the same phase names.
- Columns map to CONTRIBUTING rules: nothing merges without lead review, so
  "In review" = PR open.
