# Contributing

This is a public repo hosted under EDR2's GitHub, with registered contributors.

## Community ethos

This is a **community build** — the machine is the excuse; learning together
is the point.

- **Beginners welcome.** Every task has a mentor; claim a task and ask.
- **Document as you go.** Photos, notes, and "what I learned" belong in your
  PRs — the next newcomer learns from them.
- **Teach-back.** If you learned something, run a short session (at the EDR²
  space or as a written doc) for the next person.
- **No gatekeeping.** Questions are never dumb; answers are never condescending.
- **Safety first, always.** Mains, CRT-era voltages, and structural work are
  mentor-supervised activities only.

## Contributors wanted

We are actively looking for people with the following skills.

**How to join:**

1. **Email `contact@edr2.sg`** or message us on Facebook
   (**facebook.com/edr2community**) with your GitHub username, the skill you
   bring (see table below) — or just say **"beginner, want to learn"** — and
   your availability. The project lead will invite your GitHub account to the
   EDR2-Botiq org.
2. Alternatively, fork + PR without membership — registered status is only
   needed for write access and merges.

| Skill | Work |
|-------|------|
| **Beginner / learning track** | Pick a `good first issue` or `learning`-labeled task — a mentor works it with you and explains every step |
| **PCB designer** | Carrier board in EasyEDA (schematic + layout), JLCPCB production files |
| **FPGA / HDL** | Galaga core in Verilog for Tang Nano 9K (Z80 cores, video timing, Namco custom re-implementation, HDMI out, I2S audio) |
| **Electronics** | Power/buck rails, audio path, LCD driver-board interfacing, bench testing, fault-finding on the dead board |
| **Woodwork** | Cabinet modifications: shelf for carrier + driver board, panel tweaks, marquee frame |
| **Artist** | Artwork for cabinet/marquee/docs. **Must be original art** — no copies of Bandai Namco or Arcade1Up copyrighted artwork; trademark-safe titles only (see README trademark note) |
| **Docs / testing** | Photo build log, proofreading, on-machine playtesting |

## Roles

- **Project lead:** Tang Swee Seng ([@sweesengtang](https://github.com/sweesengtang)) — final decisions, write access, merges
- **Support:** Terence Ang ([@terenceang](https://github.com/terenceang)) — review, coordination, day-to-day assistance

Current contributors: [@the-observer07](https://github.com/the-observer07) · Victor Wee · Billy Tan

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
