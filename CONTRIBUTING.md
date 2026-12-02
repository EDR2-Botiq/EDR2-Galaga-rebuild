# Contributing

This is a public repo hosted under EDR2's GitHub, with registered contributors.

## Contributors wanted

We are actively looking for people with the following skills.

**How to join:**

1. **Email `contact@edr2.sg`** or message us on Facebook
   (**facebook.com/edr2community**) with your GitHub username, the skill you
   bring (see table below), and availability. The project lead will invite
   your GitHub account to the EDR2-Botiq org.
2. Alternatively, fork + PR without membership — registered status is only
   needed for write access and merges.

| Skill | Work |
|-------|------|
| **PCB designer** | Carrier board in EasyEDA (schematic + layout), JLCPCB production files |
| **FPGA / HDL** | Galaga core in Verilog for Tang Nano 9K (Z80 cores, video timing, Namco custom re-implementation, HDMI out, I2S audio) |
| **Electronics** | Power/buck rails, audio path, LCD driver-board interfacing, bench testing, fault-finding on the dead board |
| **Woodwork** | Cabinet modifications: shelf for carrier + driver board, panel tweaks, marquee frame |
| **Artist** | Artwork for cabinet/marquee/docs. **Must be original art** — no copies of Bandai Namco or Arcade1Up copyrighted artwork; trademark-safe titles only (see README trademark note) |
| **Docs / testing** | Photo build log, proofreading, on-machine playtesting |

## Roles

- **Project lead:** Tang Swee Seng — final decisions, write access, merges
- **Support:** Terence Ang — review, coordination, day-to-day assistance

## How to contribute

1. Request contributor access from the project lead, or fork + open a PR.
2. Open an issue before starting anything structural (core architecture, cabinet
   modifications, safety-related changes).
3. Keep changes scoped: one feature or fix per PR.
4. Cabinet modifications that affect safety (mains wiring, monitor mounting,
   coin door grounding) must be documented with photos and approved by the lead.

## Repo conventions

- `docs/` — markdown documentation, checklists, design notes
- `photos/` — machine photos for identification and build log (named by subject, e.g. `cabinet-front.jpg`, `pcb-top.jpg`)
- `fpga/` — Tang Nano 9K core (Verilog/SystemVerilog), built with Gowin EDA
- Commit messages: short imperative summary, e.g. `add monitor label photos`
