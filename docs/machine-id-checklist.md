# Machine ID Checklist

> Status: **completed** — result in [Machine identification](handbook.md#section-findings) (Arcade1Up Galaga,
> 2018). Kept as methodology reference / for future machines.

Goal: determine exactly what the machine is — original Namco Galaga, licensed
Midway version, or a bootleg/clone — and what display it uses.

## Photos to take (put them in `photos/`)

### Cabinet
1. Full front view (with marquee lit if possible)
2. Marquee / topper art close-up
3. Control panel (joystick type, button count/layout)
4. Both side panels (artwork)
5. Inside the coin door area: any ID plates, serial stickers, date stamps
6. Back / rear door interior

### Monitor
7. Monitor make/model label (corner of the tube frame or chassis).
   Common in Galaga cabs: Wells-Gardner 4900 series, Electrohome G07,
   Sanyo, or a local 19" 15.7 kHz RGB monitor.
   - Note: raster is rotated 90 deg (portrait, 224x288).

### PCB / electronics
8. Top view of the whole board set
9. Bottom view (solder side, if safe to flip)
10. Close-ups of every large chip label (ROMs, CPU, customs)
11. The oscillator/crystal — original Galaga: **18.432 MHz**
12. Power supply and wiring harness

## How to tell what it is

| Clue | Original Namco | Midway (licensed) | Bootleg/clone |
|------|----------------|-------------------|---------------|
| Silkscreen | NAMCO part numbers | MIDWAY markings | No name / odd names |
| Custom ICs | 04xx/51xx/54xx/58xx customs present | same | customs often replaced by 74xx logic |
| Crystal | 18.432 MHz | 18.432 MHz | varies |
| ROM labels | Namco numbering (5L, 5M, 5C...) | Midway labels | random |
| Art | Galaga marquee art | Galaga art | redrawn / sticker art |

## Common look-alikes (don't confuse)

- **Galaxian** (1979) — predecessor, similar cabinet family, different game
- **Gaplus / Galaga 3** (1984) — sequel hardware
- **Galaga '88 / '90** — much later, different board
- Bootleg clones (e.g. "Cosmic Monster"-era redraws) — often identical PCBs with renamed ROMs

## Display facts to record

- Tube size (19" vs 13")
- Monitor chassis model number
- Sync type on the chassis input: composite sync / H+V / TTL or analog RGB
- Whether the CRT is actually dead, and if the chassis can be tested separately
