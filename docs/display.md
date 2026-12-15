# Display

## Current monitor

The Tang Nano 9K drives a standalone HDMI LCD monitor directly. The 720p
build centers an 864 × 672 game image in a 1280 × 720 frame at 60 Hz.
The viewport uses 3× scaling, scanlines and a glow filter. The cabinet
uses a portrait monitor orientation. HDMI carries 48 kHz, 16-bit stereo
PCM with the same game mix on both channels.

The 720p CRT build was played on hardware during the S2 audio check.
Check the intended cabinet monitor before mounting it. See the
[FPGA notes](../fpga/tn9k/README.md#architecture) for timing and the
[board checks](programming.md#4-post-flash-hardware-verification).

## Original panel and driver kit

The [HDMI-to-LVDS kit](../photos/driver-board-kit.png) failed the bench
test with the original panel. The project retired the scaler and its
audio extraction path. The following identification details are retained
for the [original cabinet](original-hardware.md).

Label on back: **M170ETN01 1**, barcode date code `Gi201809`, "MADE IN CHINA",
"LIGHT GUIDE: PMMA".

- Panel: **AUO (AU Optronics) M170ETN01.1** (datasheet in
  [panel PDF](datasheets/M170ETN01.1.pdf), 32 pp.)
- Size: 17.0" a-Si TFT-LCD, TN normally white
- Resolution: **1280 (RGB) x 1024 (SXGA)**, 5:4 aspect
- Colors: 16.7M (6-bit + Hi-FRC), driven as 8-bit LVDS
- Interface: **dual-channel (odd/even) 8-bit LVDS**, **30-pin 1.0 mm**
  connector; panel power **5.0 V typ** on the LVDS connector
- Backlight: **WLED**, separate **6-pin** backlight connector, no integrated
  driver (external constant-current driver required), 250 cd/m2, 30k hours
- Active area 337.92 x 270.34 mm; outline 358.5 x 296.5 mm; 0-50 C
