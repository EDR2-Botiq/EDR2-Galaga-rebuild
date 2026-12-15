# Original Arcade1Up Galaga hardware (Gen 1, 2018)

Community-documented architecture of the stock electronics, plus what we can
reuse. Verified facts vs assumptions are marked.

## Stock electronics

The [Arcade1Up main board](../photos/stock-board-top-cropped.png) combined
the game processor, storage, power conversion, inputs and audio amplifier.
A separate header fed the [original LVDS panel](display.md#original-panel-and-driver-kit).
See [machine identification](findings.md) for the board observations and
remaining questions about the failure.

The 40-pin ribbon connects the main board to the control deck. Tang Swee
Seng traced the switch pairs, rocker and speaker wiring on 2026-12-03.
The deck has a two-way stick, one Fire button, two Start buttons and a
three-position volume switch. No supply rails were found on the ribbon.
The [trace log](controls-pinout-trace-log.md) records the measurements
and the [pinout](controls-pinout.md) marks uncertain grounds.

## What the rebuild reuses

The [carrier](adapter-pcb.md) keeps the deck connector and routes the
switch closures to the Tang Nano 9K. The [bench pin sheet](pin-sheet.md)
identifies which controls are enabled. Video and audio go directly to the
HDMI monitor. The stock speaker and the v1 carrier audio options are unused.
