# NFC coin insert (concept)

Status: **proposed / under consideration** — replace the coin button with a
physical NFC "coin" tap, for the public-deployment version of the machine.

## The idea

Players don't press a coin button — they tap a physical arcade token on the
cabinet. Tokens are custom: a 3D-printed coin-sized shell with an NFC sticker
(NTAG213/215-class, 13.56 MHz) embedded inside.

- **1 tap = 1 game credit** by default
- Special tokens (different color/print) can grant **3 games per tap**
  (e.g. member tokens, event tokens)
- Venue controls token issuance — no payment handling in the machine itself

## Why it fits this machine

- Authentic physical interaction (insert coin!) without coin mechs or the
  fragile Arcade1Up coin buttons
- Perfect community/education feature: token design (CAD + print), reader
  wiring, and FPGA protocol work are all learnable, small-scope tasks
- Nothing security-critical: credits live in the machine; a lost token costs
  nothing

## Hardware options (both hobby-standard)

| Reader | Interface | Notes |
|--------|-----------|-------|
| PN532 module | UART (HSU, 115200) or SPI/I2C | Better range/ease; simple frame protocol; reads Mifare UID |
| MFRC522 module | SPI | Cheapest, very common; SPI master in FPGA is straightforward |

Mounting: reader antenna behind the cabinet wall/panel near the coin door
position — 13.56 MHz reads through wood/acrylic up to ~1-3 cm, so a recessed
mount behind a thin panel works. Token read range target: tap-to-surface.

## FPGA / system integration

- Reader interface block (SPI or UART master) in the 9K + tiny command
  state machine -> UID
- Credit module: tap -> +1 credit (or +3 for tagged "3-game" UID in the
  whitelist), shown via the game's own coin/credit UI (free-play DIP off)
- Whitelist of token UIDs held in flash alongside ROMs; venue can issue more
  by editing the list

**Decided 2026-12-07 (in the TN9K RTL now):** reader will be a **PN532**.
Until the full reader interface block exists, the 9K takes a single
**tap pulse input** (`nfc_coin_n`, pin 36, active-low) driven by the reader
circuit: each tap adds `NFC_COINS_PER_TAP` coins (top-level parameter,
default 1) as 50 ms coin pulses spaced 100 ms apart, and **never
auto-starts** — the player presses START 1P or START 2P to play.

## Carrier provision (phase 4)

Reserve a 6-pin header on the carrier (3.3 V, GND, SPI/UART x4 or UART x2 +
IRQ) so the NFC reader is a plug-in option, not a redesign.

## Open questions

- Reader choice: PN532 (range/ease) vs MFRC522 (cost) — decide at carrier
  schematic time
- Token shell design: 3D-print in two halves with sticker sandwiched; print
  color codes the 1-game vs 3-game tokens
- Multi-tap debounce (one tap = one credit; require tag removal between taps)
- Behavior when out of credits: game shows INSERT COIN as usual
