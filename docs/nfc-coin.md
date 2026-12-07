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

## Reader and carrier interface

Mount the PN532 and a small 3.3 V MCU together near the tap surface. The MCU hosts the local I²C bus, reads the token and drives one open-drain output to carrier J5. Choose a reader breakout whose SDA and SCL pull-ups are compatible with the MCU's 3.3 V pins.

| J5 pad | Carrier net | Reader-side connection |
|---|---|---|
| 1 | V3V3 | Optional module supply from the Tang. Verify combined MCU and active-reader current against available regulator capacity. Leave this pad open if using a separate regulator. |
| 2 | GND | Common signal return |
| 3 | TAP_IN | Open-drain tap output, released during reset. The carrier provides ESD protection, a 330 Ω series resistor and a 10 kΩ pull-up to the Tang's 3.3 V rail. |

The FPGA receives the protected pulse at J3 pad 3 (FPGA package pin 36). Reader firmware should accept a token once and wait for removal before rearming. The existing RTL maps each accepted pulse to `NFC_COINS_PER_TAP` coin events (default 1). The player presses START separately. Different token values will require a reader firmware policy for generating distinct credit events.

## Open questions

- Select the MCU and PN532 breakout, then measure active-reader current.
- Token shell design: 3D-print in two halves with sticker sandwiched; print
  color codes the 1-game vs 3-game tokens
- Bench-test removal detection and the pulse timing against the FPGA debounce.
- Behavior when out of credits: game shows INSERT COIN as usual
