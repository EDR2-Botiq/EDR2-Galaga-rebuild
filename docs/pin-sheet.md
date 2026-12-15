# Pin sheet — Tang Nano 9K Galaga prototype

Use the [FPGA constraints](../fpga/tn9k/boards/tn9k/galaga.cst) for
package pin assignments, the [deck trace](controls-pinout.md) for IDC
measurements and the [carrier socket table](adapter-pcb.md#socket-and-controls)
for J3 pad numbers. These are three different numbering systems.

Left, Right, Fire and START 1P were confirmed in play on 2026-12-07.
The 720p CRT build also passed the S2 audio check on 2026-12-16.
NFC and the spare coin input passed place and route. Their bench checks
are separate from the cabinet switch tests.

**Reserved** means the PCB design allows for the signal but the current
FPGA build has no active port. Leave START 2P, VOL and DIP inputs unwired
until the ports and constraints are enabled and checked.

## 1. Rules before wiring

1. **Deck switches close to GND.** Never feed voltage
   into an FPGA pin. Inputs are active-low with internal pull-ups: pin reads
   0 = pressed / ON, 1 = released / OFF.
2. **Never connect anything to the 1.8 V bank** (onboard S1, S2, LEDs —
   pins 3, 4, 10, 11, 13, 14, 15, 16). Cabinet wiring uses 3.3 V pins only.
   The socket also exposes eight 1.8 V signals on **J3 pads 40–47** (FPGA package pins 79–86). All eight are intentional no-connects on the carrier. The 24 input pull-ups and four ESD-array rail pins use the Tang's 3.3 V output on J3 pad 25. J3 pad 26 is ground and pad 31 is the Tang's 5 V power input. These are **socket pad numbers**. [Sipeed Tang Nano 9K schematic, GW1NR sheet](https://learn.lushaylabs.com/content/files/2022/08/Tang_Nano_9K_3672_schematic.pdf#page=2)
3. Ribbon ground = IDC **14, 18** (confirmed); **29, 30, 31, 32** probable —
   beep each to 14 before trusting.
4. If a new pin is rejected by the Gowin build, pick another free pin and
   update `galaga.cst` + this sheet together.

---

## 2. Cabinet ribbon hookup (40-pin IDC → FPGA)

Wire each deck switch between its FPGA pin and ribbon ground. Nothing else
goes to the FPGA — power and speaker stay on the carrier.

| IDC | Deck switch | → FPGA pin | Signal | Verify | Note |
|---:|---|---:|---|---|---|
| 21 | **Joystick LEFT** | 48 | `left_n` | in game | |
| 22 | **Joystick RIGHT** | 49 | `right_n` | in game | |
| 23 | **FIRE** | 31 | `fire_n` | in game | |
| 12 | **START 1P** | 32 | `start1_n` | in game | |
| 11 | **START 2P** | — | disabled (pin 33 reserved) | — | |
| 37 | **VOL line A** (3-pos switch) | — | disabled (pin 34 reserved) | — | both 37 and 38 open = MED (confirmed) |
| 38 | **VOL line B** (3-pos switch) | — | disabled (pin 35 reserved) | — | which line = LOW vs HIGH: bench test |
| 14, 18 | Ground | board GND | — | confirmed | |
| 29–32 | Ground | — | — | probable | beep to 14 first |
| 19, 20 | Up/Down connector | — | — | — | unused on Galaga (2-way stick) |
| 35, 36 | Power rocker | — | — | — | J9 dry contacts, no supply on the ribbon |
| 39, 40 | Speaker | — | — | — | unused with HDMI audio |

The deck has no coin switch. Use S2 or the planned NFC reader. The
spare `coin1_n` input on FPGA pin 50 has no carrier connection.

## 3. NFC and audio

The [NFC controller](nfc-coin.md#reader-and-carrier-interface) drives an
active-low pulse on J5 pad 3 (FPGA pin 36). After five stable samples
(about 49 ms), the FPGA emits `NFC_COINS_PER_TAP` coins, one by default.
Each coin pulse lasts 50 ms in a 250 ms interval. Press START 1P separately.

[HDMI carries audio](display.md) to the monitor. The speaker pair and
optional carrier audio circuits are unused.

## 4. Onboard only — do NOT wire to the cabinet (1.8 V bank)

| Pin | Item | Function |
|---:|---|---|
| 3 | S2 | **Coin + Start 1P** at the title screen. During play, adds one credit with one chime at default coinage. |
| 4 | S1 | **Soft reset** |
| 10 | `led_n[0]` | PLL lock |
| 11 | `led_n[1]` | Left held |
| 13 | `led_n[2]` | Right held |
| 14 | `led_n[3]` | Fire held |
| 15 | `led_n[4]` | Coin or Start activity |
| 16 | `led_n[5]` | Heartbeat |

---

## 5. Game settings

The [DIP reference](dip-switches.md) lists the build-time settings.
S1 resets the game with the same compiled values.

## 6. Other package pins

| Pin | Signal | Role |
|---|---|---|
| 50 | `coin1_n` | Spare coin input with internal pull-up |
| 52 | `clk` | 27 MHz oscillator |
| 69 / 68 | `hdmi_clk_p/n` | TMDS clock |
| 71 / 70, 73 / 72, 75 / 74 | `hdmi_data_p/n[0..2]` | TMDS data |

On the Tang module, Left and Right share SPI LCD P2 positions 8 and 4.
Fire, START 1P and Coin share RGB LCD J4 positions 38, 37 and 40.
The carrier's J4 is the deck ribbon connector.

## 7. Bench checklist

**S2 audio check passed on 2026-12-16** with the 720p CRT build. Repeat
the [post-flash button check](programming.md#4-post-flash-hardware-verification)
after changes to the credit or sound logic.

### Open checks

1. Check reserved pins against the module pinout and rerun place and route before enabling them.
2. CON1 pin-1 orientation (ribbon red stripe).
3. VOL switch: record which of IDC 37/38 grounds on LOW and on HIGH.
4. Grounds: beep IDC 29–32 to IDC 14.
5. PN532 reader circuit: build and test tap → pin 36 pulse.
6. Player flow check: tap → INSERT CREDIT → press START 1P → game starts.
