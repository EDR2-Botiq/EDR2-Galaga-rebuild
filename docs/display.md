# Display

## Current Display (Active)

Bench testing showed that the stock **AUO M170ETN01.1 LVDS panel + HDMI→LVDS driver board kit is not working** (along with the driver-board audio extraction path). The rebuild now uses a **standalone HDMI LCD monitor** receiving `720×480p59.94` video (2× pre-rotated `576×448` portrait viewport inside a landscape frame) and `48 kHz` 16-bit stereo PCM **HDMI audio** directly from the Tang Nano 9K.

The `720p` branch targets `1280×720p60` with a centered, 3× pre-rotated `864×672` viewport and the same `48 kHz` HDMI audio. See the [Tang Nano 9K build notes](../fpga/tn9k/README.md) for the higher TMDS clock and board verification status.

- No HDMI→LVDS scaler board is used.
- No separate audio DAC (I2S / PCM5102) or driver-board audio extraction is used — audio goes directly to the HDMI LCD monitor.

---

## Archived / Superseded (not used): AUO M170ETN01.1 + HDMI→LVDS driver board

The sections below are preserved as historical documentation of the original cabinet panel identification and LVDS driver-board assessment prior to switching to a standalone HDMI LCD monitor.

### Identified panel (photo contributed by Swee Seng, not used)

Label on back: **M170ETN01 1**, barcode date code `Gi201809`, "MADE IN CHINA",
"LIGHT GUIDE: PMMA".

- Panel: **AUO (AU Optronics) M170ETN01.1** (datasheet in
  `docs/datasheets/M170ETN01.1.pdf`, 32 pp.)
- Size: 17.0" a-Si TFT-LCD, TN normally white
- Resolution: **1280 (RGB) x 1024 (SXGA)**, 5:4 aspect
- Colors: 16.7M (6-bit + Hi-FRC), driven as 8-bit LVDS
- Interface: **dual-channel (odd/even) 8-bit LVDS**, **30-pin 1.0 mm**
  connector; panel power **5.0 V typ** on the LVDS connector
- Backlight: **WLED**, separate **6-pin** backlight connector, no integrated
  driver (external constant-current driver required), 250 cd/m2, 30k hours
- Active area 337.92 x 270.34 mm; outline 358.5 x 296.5 mm; 0-50 C

Context: the machine is an **Arcade1Up Galaga** home cabinet (3/4-scale
replica, 2018 date code). The panel is mounted **rotated 90 deg (portrait)**
for vertical games like Galaga.

### Driving the panel from the Tang Nano 9K (superseded)

The 9K cannot serialize LVDS directly at the required per-lane rates, so the
chain is: **Tang Nano 9K HDMI out -> HDMI-to-LVDS LCD driver board -> panel**.

### Driver board: ordered

Ordered by Swee Seng (listing photo: `photos/driver-board-kit.png`): Chinese
"液晶屏改装HDMI显示器 驱动板套件" kit, ~¥36.80, marketed **specifically for
M170ETN01.1** (also lists M190PW01V8, T215HVN01.1). **Status: ordered,
awaiting delivery.** Kit contents per photo:

- Main scaler board: HDMI + VGA input, DC barrel power input, LVDS header
- "恒流一体" = built-in constant-current WLED backlight driver (panel
  datasheet confirms WLED backlight, 6-pin connector, external driver needed)
- Button/keypad daughter board (menu/source controls) + cables
- Panel-specific LVDS cable and backlight harness

### Will the kit work? (assessment)

Very likely yes — it was sold specifically for M170ETN01.1, which is the
standard "panel conversion kit" class (scaler + panel-matched LVDS cable +
WLED constant-current driver). Conditions to verify on arrival:

- Cable is **30-pin dual-channel** LVDS (this panel is odd/even dual-channel,
  6-bit + Hi-FRC as 8-bit) — a single-channel cable would show a garbled or
  half-width image
- Kit PSU is 12 V with enough current (board bucks 5 V for the panel)
- Scaler accepts our target HDMI format — ideally **1280x1024@60** so the
  x4-scaled game displays pixel-perfect with no rescale; if it only takes
  1024x768/720p it will still work, just with slight scaling softness
- If the image is wrong (wrong cable/firmware), remedies: ask the seller for
  the M170ETN01.1 firmware/cable, or reflash the scaler (RTD2660-class boards
  are ISP-flashable)

On-arrival bench test (before any cabinet wiring):

1. Connect LVDS cable + backlight harness to the panel, 12 V DC in.
2. Feed HDMI from a laptop; confirm image and menu operation.
   - If it lights up: panel is good, the dead machine's failure is the stock
     board, not the display.
3. Note which HDMI input timings the scaler accepts (try 1280x1024@60,
   1024x768@60, 720p) — decides the FPGA's output format.
4. Check the kit's 12 V PSU rating; compare with whatever supply is inside
   the Arcade1Up cabinet before reusing cab power.

### Rotation note

> Prototype status (`fpga/tn9k`): renders a 2x pre-rotated 576x448 viewport in a
> 720x480p59.94 HDMI frame, not the 1280x1024 x4 layout below. Re-targeting to
> the panel scaler's accepted format awaits the driver-board bench test.

The panel stays rotated 90 deg in the cabinet; the scaler cannot rotate.
The FPGA video module will render the portrait 224x288 game **pre-rotated**
into the landscape HDMI frame (x/y swap at VRAM readout) so it appears
upright in the cabinet.

Aspect handling: usable raster after rotation is 1024x1280. Galaga's 224x288
(7:9) at x4 integer scale = 896x1152, leaving small even margins in both axes.

### Direct LVDS from a bigger Tang board? (checked, no)

Requirement: 1280x1024@60 **dual-channel** LVDS = 2 clock lanes + 8 data
lanes; each channel carries half the frame (~54 MHz pixel clock), serialized
7:1 = **~378 Mbps per lane**.

- **Tang Nano 20K (GW2AR-18, Arora-V):** No. ~400 Mbps DDR I/O ceiling, no
  high-ratio hard serializer, 3.3 V banks (true LVDS output needs 2.5 V), and
  we need 10 differential pairs + panel 5 V + WLED constant-current drive.
- **Tang "25K" (it's the Tang Primer 25K, GW5A-25, Arora-5):** chip class is
  fast enough on paper, but the Dock explicitly does NOT expose the MIPI
  high-speed pins, and the regular 75 I/O would need 2.5 V LVDS-capable banks
  + adjacent pin pairs + a custom 7:1 serializer (IOLOGIC/DDR). Not practical
  on this board. A GW5AST-based Tang Mega 138K with exposed D-PHY would be the
  only realistic Gowin route — overkill and ~10x the cost of the driver board.
- Even with direct LVDS we would still need a WLED constant-current driver for
  the 6-pin backlight connector — the scaler kit already includes one.

**Decision (updated):** The AUO M170ETN01.1 panel + HDMI→LVDS driver board kit did not work on bench testing and was dropped. We now use the **Tang Nano 9K driving a standalone HDMI LCD monitor** directly (video + 48 kHz HDMI audio).

### Panel interface notes (archived, not used)

- [x] Manufacturer/model: AUO M170ETN01.1 (datasheet in `docs/datasheets/`)
- [x] Interface: dual-channel 8-bit LVDS, 30-pin 1.0 mm, 5 V panel power
- [x] Backlight: WLED, 6-pin connector, needs external constant-current
      driver (the purchased kit has it built in)
- [ ] Verify kit's LVDS cable is 30-pin dual-channel and mates with the panel
- [ ] Accepted HDMI input timings (from scaler menu)
