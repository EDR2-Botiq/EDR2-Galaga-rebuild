# Galaga cabinet rebuild — product requirements

**Build together, play together.**

**Draft for community review · 8 December 2026**

Restore the 2018 Arcade1Up Galaga cabinet to public play at EDR². A visitor should be able to walk up, start a game and play using the original deck. Community members should be able to assemble one carrier with an iron, hot air and a hotplate, then service the cabinet using the project handbook.

## People and outcomes

| Who | What success looks like |
|---|---|
| Visitor | Understand how to start from the cabinet signage, play a complete game on the original controls and see the cabinet return to attract mode for the next visitor. |
| Community builder | Take part in electronics, FPGA development, cabinet work, artwork or testing. A newcomer can complete a hands-on task with a mentor and record the result for the next builder. |
| Venue operator | Start the exhibit, check display, controls and sound, recover from a power cycle and identify a replaceable part using the handover guide. |

## Project deliverables

| Workstream | Deliverable | How the team accepts it |
|---|---|---|
| FPGA game core | A reproducible Tang build with the three-CPU game system, video, sound, cabinet inputs and user-provided ROM loading. | A second builder follows the build and programming instructions. On the bench, the team compares known game frames and recognizable sounds with the arcade reference and completes an attract-mode run and a game. [FPGA build guide](../fpga/tn9k/README.md) |
| Cabinet restoration | A mounted panel and driver board, removable electronics, a freely moving two-way stick, secured cables and service access. | Inspect the stick and switches, test all deck controls after installation, check cable strain relief and confirm that a builder can remove the Tang and reconnect the original keyed harness. [Cabinet hardware](handbook.md#section-original-hardware) |
| Electronics and display | A working carrier, protected power distribution, correctly oriented video, sound and persistent scores. | Complete the subsystem tests below on the assembled hardware and record the selected supply, video timing and audio path. |
| Community build | Mentored build sessions, original field records, build photos and instructions that another member can follow. | Record what was built and tested after each physical session. Have a member use the published instructions for a build or maintenance task and incorporate their corrections. [Contributor guide](../CONTRIBUTING.md) |
| Public exhibit | Original cabinet artwork, EDR² credits, visitor instructions, venue signage and a maintenance guide covering power cycling, module replacement and ROM reload. | Install the artwork and signage, verify its QR destination, run the cabinet for eight hours and collect feedback from a visitor playtest and an operator handover. |

The public repository distributes the design, build instructions and appropriately licensed source. Each builder supplies their own game ROMs. Record the upstream core licensing decision and the project lead’s hardware licence decision before packaging a public release. [Licensing notes](handbook.md#section-licensing)

## What the build must deliver

| Area | Requirement | Acceptance test |
|---|---|---|
| Gameplay and display | Run Galaga on the team’s Tang Nano 9K using user-supplied ROMs. Drive the existing 17-inch AUO panel through its HDMI-to-LVDS kit. | From cold power-on, reach attract mode and finish a game. Confirm the entire playfield is visible, correctly rotated and stable at a timing the actual scaler accepts. |
| Controls | Reuse the keyed 40-pin deck harness. Support left, right, fire, both start buttons and the three-position volume switch. Two physical eight-position arcade DIP banks set game options at reset. | Exercise each control in game, confirm the LOW/MED/HIGH positions and verify settings from both DIP banks after reset. |
| Mechanical fit and assembly | Fit a removable Tang on the 100 × 100 mm carrier. Use five plated M3 mounting holes, including support between the DIP banks. Keep the stock harness intact and leave the optional audio area accessible after manufacture. | Dry-fit the board, standoffs and mating plugs. Operate both DIP banks with the board mounted. Demonstrate access for fitting the amp and screw terminal with the Tang removed. |
| Power and FPGA I/O | Feed protected cabinet 12 V to the display driver. Use the onboard through-hole LM2596T-5.0 to supply the 5 V rail. Reference external control and EEPROM signals to 3.3 V and leave the Tang’s 1.8 V socket signals unconnected. Read SWA and SWB through separate 3.3 V PCF8574N expanders on the shared EEPROM bus. | Check connector polarity and FPGA bank mapping. Before fitting the Tang, measure the output unloaded and at the estimated 1.5 A peak load. Record ripple, temperatures and voltage after the isolation diode. Verify 3.3 V after fitting the Tang. |
| Audio | Build for HDMI audio first. If the display cannot play it, fit the optional onboard MAX98357A, its zero-ohm isolation links and J12 for one 4 Ω mono speaker. | Play the theme, shots and explosions through the chosen output. For the speaker build, connect the speaker across the two driven J12 terminals and confirm volume operation. |
| Persistent storage | Use the onboard 24LC02B/P EEPROM for saved settings and high scores. Reserve all four Tang microSD SPI signals for optional card access during gameplay. | Boot without a card and with a blank EEPROM. Save a setting and a qualifying score, power off and verify both after restart. Exercise the controls while reading a card in the optional SD-enabled build. Interrupt a later save and confirm that the cabinet boots with a usable score record. |
| Public operation and handover | Support free play and attract mode. Give the venue a repeatable power-cycle and recovery procedure. | Complete an eight-hour cabinet run, record regulator and display-driver temperatures, then have a member outside the build team start and play a game using the venue instructions. |

## Build choices and open decisions

- **First assembly.** Reuse the owned Tang and populate the HDMI-first carrier. The fitted-parts estimate is about US$24, plus board fabrication and shipping. For this one-off board, hand assembly and repair access take priority over the lowest part price. [Parts budget](handbook.md#section-budget)
- **Display and supply.** The scaler bench test determines the HDMI timing and whether to populate the speaker circuit. The brick label, measured combined load and thermal test determine whether the original supply is suitable. [Display procedure](handbook.md#section-display) · [Carrier bring-up](handbook.md#section-adapter-pcb)
- **Optional NFC.** If the venue chooses token play, an external reader and MCU must issue one credit event per accepted tap at J5 and wait for token removal before rearming. The player then presses START. Reader selection and credit policy remain open. [NFC design](handbook.md#section-nfc-coin)

## Delivery status

| Milestone | Evidence of completion |
|---|---|
| Desk-playable prototype | The Tang, carrier, panel and controls run a full game together. The team records the power measurements, display format, audio path and controls results. |
| Cabinet-playable build | The electronics are mounted and serviceable. Controls, sound and score persistence pass again in the cabinet after a cold start. |
| Public handover | The endurance run, original artwork, signage, visitor playtest and operator walkthrough are complete. Build notes and recovery instructions are available to the venue. |

The FPGA prototype runs, and left, right, fire and START 1P have been verified in game. The carrier schematic and routed PCB passed EasyEDA design checks. Physical fit, prototype fabrication and validation on the assembled cabinet remain open. The EEPROM is wired into the design, but the current firmware loses scores at power-off. The project checklist tracks implementation and bench evidence. [Project TODO checklist](handbook.md#section-roadmap)
