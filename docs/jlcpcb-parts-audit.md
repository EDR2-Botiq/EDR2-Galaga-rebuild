# Galaga carrier JLCPCB parts audit

Checked 8 December 2026. J1 takes 12 V through a board-mounted barrel jack. J2 supplies protected 12 V through a pluggable terminal block. The Tang drives the onboard MAX98357A over I²S. The amplifier drives the speaker pair on J4 pins 39 and 40.

| Configuration | Parts per carrier (USD) |
|---|---:|
| Base carrier, including barrel jack, J2 mating plug and two Tang sockets (J5 DNP) | 19.1391 |
| Optional MAX98357A circuit with output to J4, incremental | 1.3163 |
| **Carrier with MAX98357A fitted (J5 DNP)** | **20.4554** |

These estimates multiply JLCPCB’s displayed unit price by fitted quantity. They assume the candidate parts below pass fit checks. The catalog search supplied one price per SKU without a quantity tier. PCB fabrication, assembly, feeder and through-hole charges, overage, minimum purchase quantities, shipping, tax and external hardware are excluded. A JLCPCB assembly quote determines the payable total.

## Base carrier

Six fitted SKUs showed zero stock, affecting 11 placements. One fitted header has no supplier code, and the J3 module code returned no exact catalog match. The table costs available candidates for those positions. At the reported stock, U4 limits the proposed BOM to **two carriers** before assembly overage. U5/U6 have 47 pieces for 23 pairs.

| References | Qty | CAD code · stock · USD each | Costed JLCPCB part | Stock | USD each | USD line |
|---|---:|---|---|---:|---:|---:|
| J1 | 1 | C84007 | DC-005C-20A [C84007](https://jlcpcb.com/partdetail/C84007) | 10,414 | 0.2337 | 0.2337 |
| J2 | 1 | C430457 | DB2EVC-5.08-2P-BK [C430457](https://jlcpcb.com/partdetail/C430457) | 1,205 | 0.1219 | 0.1219 |
| F1 | 1 | [C3761130](https://jlcpcb.com/partdetail/C3761130) · 0 · 0.4153 | MF-RX300/72-0 [C1562068](https://jlcpcb.com/partdetail/C1562068) | 94 | 0.7320 | 0.7320 |
| D1, D2 | 2 | [C142458](https://jlcpcb.com/partdetail/C142458) · 0 · 0.0557 | SS34 [C8678](https://jlcpcb.com/partdetail/C8678) | 1,770,706 | 0.0344 | 0.0688 |
| J9 | 1 | Unassigned | PZ254V-11-02P [C492401](https://jlcpcb.com/partdetail/C492401) | 732,353 | 0.0169 | 0.0169 |
| R1 | 1 | Same · 35,065,146 · 0.0028 | 0805W8F1001T5E (1kΩ) [C17513](https://jlcpcb.com/partdetail/C17513) | 35,065,146 | 0.0028 | 0.0028 |
| LED1 | 1 | [C9900002364](https://jlcpcb.com/partdetail/C9900002364) · 0 · 0.0007 | 204-10SDRD/S530-A3-L [C84774](https://jlcpcb.com/partdetail/C84774) | 160,534 | 0.0336 | 0.0336 |
| U1 | 1 | Same · 58 · 2.7820 | LM2596T-5.0/NOPB [C9714](https://jlcpcb.com/partdetail/C9714) | 58 | 2.7820 | 2.7820 |
| L1 | 1 | Same · 420 · 1.6751 | SRR1210-680M (68uH) [C2041823](https://jlcpcb.com/partdetail/C2041823) | 420 | 1.6751 | 1.6751 |
| D3 | 1 | Same · 46 · 0.1615 | SB560 [C139684](https://jlcpcb.com/partdetail/C139684) | 46 | 0.1615 | 0.1615 |
| C7 | 1 | Same · 736 · 0.3636 | EEUFR1V331U (330uF) [C407958](https://jlcpcb.com/partdetail/C407958) | 736 | 0.3636 | 0.3636 |
| C8 | 1 | Same · 64 · 0.2458 | EEUFR1E331 (330uF) [C407891](https://jlcpcb.com/partdetail/C407891) | 64 | 0.2458 | 0.2458 |
| U4 | 1 | Same · 2 · 1.0644 | 24LC02B/P [C1349252](https://jlcpcb.com/partdetail/C1349252) | 2 | 1.0644 | 1.0644 |
| R56, R57 | 2 | Same · 5,851,345 · 0.0024 | 0805W8F4701T5E (4.7kΩ) [C17673](https://jlcpcb.com/partdetail/C17673) | 5,851,345 | 0.0024 | 0.0048 |
| C12, C13, C14 | 3 | Same · 1,095,439 · 0.0118 | CL21B104KBCNNNC (100nF) [C1711](https://jlcpcb.com/partdetail/C1711) | 1,095,439 | 0.0118 | 0.0354 |
| J3 Tang Nano 9K module (DNP) | 0 | [C9900152795](https://jlcpcb.com/partdetail/C9900152795) · no exact result | User-supplied plug-in module | — | — | 0.0000 |
| J3 carrier sockets | 2 | Unassigned | HC-PM254-8.5H-1x24PZ [C41376163](https://jlcpcb.com/partdetail/C41376163) | 17,049 | 0.2617 | 0.5234 |
| J4 | 1 | [C2911648](https://jlcpcb.com/partdetail/C2911648) · 0 · 0.0007 | DC3-2.54-40PAS [C5156665](https://jlcpcb.com/partdetail/C5156665) | 137 | 0.3691 | 0.3691 |
| R2, R4, R6, R8, R10, R12, R14, R16 | 8 | Same · 1,130,837 · 0.0036 | 0805W8F3300T5E (330Ω) [C17630](https://jlcpcb.com/partdetail/C17630) | 1,130,837 | 0.0036 | 0.0288 |
| R3, R5, R7, R9, R11, R13, R15, R17 | 8 | Same · 40,054,159 · 0.0031 | 0805W8F1002T5E (10kΩ) [C17414](https://jlcpcb.com/partdetail/C17414) | 40,054,159 | 0.0031 | 0.0248 |
| ESD1, ESD2, ESD3, ESD4 | 4 | [C323793](https://jlcpcb.com/partdetail/C323793) · 0 · 0.0855 | USBLC6-2SC6 [C7519](https://jlcpcb.com/partdetail/C7519) | 15,986 | 0.1734 | 0.6936 |
| SWB, SWA | 2 | [C129064](https://jlcpcb.com/partdetail/C129064) · 0 · 0.4700 | DS-08RP [C458084](https://jlcpcb.com/partdetail/C458084) | 5,940 | 0.4995 | 0.9990 |
| J5 (DNP) | 0 | C403774 | Seeed 1125S-4P, vertical through-hole Grove, 2.0 mm. [JLCPCB C403774](https://jlcpcb.com/partdetail/C403774) · [Seeed 10-pack](https://www.seeedstudio.com/Grove-Universal-4-pin-connector.html) | JLCPCB 0; Seeed pack in stock | 0.0990 | 0.0000 |
| U5, U6 | 2 | Same · 47 · 4.3474 | PCF8574N [C2879047](https://jlcpcb.com/partdetail/C2879047) | 47 | 4.3474 | 8.6948 |
| J2 mating plug | 1 | Unassigned | DB2EK-5.08-2P-BK-S [C430453](https://jlcpcb.com/partdetail/C430453) | 2,678 | 0.2633 | 0.2633 |

### Checks before ordering

- J1 is priced with a right-angle 24 V, 3 A jack with a 2.0 mm center contact. Verify plug fit, polarity, combined carrier/display current and board-edge clearance before applying power. J2 retains the 5.08 mm pluggable block. Verify its mating plug, wire entry and protected 12 V polarity.
- Confirm J4 shroud outline, key orientation and pin 1 against the stock IDC cable. Check the J3 sockets’ 8.5 mm body height against module header length and cabinet clearance. The J3 price covers two 24-position female strips.
- J9 uses a vertical 1×2 header. Verify post length for the mating leads.
- J5 uses a keyed four-pin Grove connector for the existing 3.3 V digital NFC pulse interface. Assign pin 1 to the active-low open-drain pulse, leave pin 2 open, connect pin 3 to 3.3 V and pin 4 to GND. The PCB uses the Seeed through-hole footprint. [Seeed Grove design guide](https://www.seeedstudio.com/blog/2022/11/18/seeed-grove-designers-guide-pcb-design-guidelines-and-more/)
- Leave J5 unpopulated on both carrier builds. For a later NFC retrofit, Seeed lists the connector at US$0.99 per ten-pack.
- F1’s candidate matches the Bourns 3 A hold, 6 A trip, 72 V ratings and 10.2 mm pitch. JLCPCB lists 19.8 s maximum trip time for the candidate and 15 s for the assigned part. Check the manufacturer’s curves at the same fault current, plus lead form and height, before approving it. For D1/D2 verify the SMA outline and diode band. For ESD1–4 verify the six-pin assignment. For LED1 verify lead spacing and polarity against the 2.00 mm footprint.
- Both DIP codes identify Hroparts DS-08RP. The handbook’s code has stock. Confirm the 7.62 mm row spacing and switch direction before using it on SWA and SWB.

## Optional MAX98357A audio circuit

Tang FPGA pins 32 (BCLK), 31 (LRCLK) and 49 (DATA) feed U3 through R51–R53. Fit R54 and R55 to carry U3’s differential Class-D output to J4 pins 39 and 40. Connect the speaker across the pair and keep both conductors isolated from ground. Omit the separate J12 speaker terminal.

| References | Qty | JLCPCB part | Stock | USD each | USD line |
|---|---:|---|---:|---:|---:|
| U3 | 1 | MAX98357AETE+T [C910544](https://jlcpcb.com/partdetail/C910544) | 30,704 | 1.2478 | 1.2478 |
| C10 | 1 | 100 nF [C1711](https://jlcpcb.com/partdetail/C1711) | 1,095,439 | 0.0118 | 0.0118 |
| C11 | 1 | 10 µF [C9807](https://jlcpcb.com/partdetail/C9807) | 2,633,447 | 0.0372 | 0.0372 |
| R50, R54, R55 | 3 | 1206 0 Ω [C17888](https://jlcpcb.com/partdetail/C17888) | 1,789,833 | 0.0039 | 0.0117 |
| R51, R52, R53 | 3 | 0805 0 Ω [C17477](https://jlcpcb.com/partdetail/C17477) | 3,763,158 | 0.0026 | 0.0078 |

For a build with audio, include the nine placements above when exporting the assembly BOM. J4 is the only speaker connector.

## External and mechanical items

| Item | Quantity | Cost and availability treatment |
|---|---:|---|
| Tang Nano 9K, cabinet supply, display/driver and deck harness | Existing set | Reused under the handbook assumptions. No new purchase included. |
| M3 standoffs and screws | 5 sets | No exact JLCPCB item verified. Handbook allowance is US$1–3 total. Confirm height and thread. |
| Optional NFC reader | 1 | [C56622793](https://jlcpcb.com/partdetail/C56622793) PN5321-Module, 20 in stock at US$9.1369. Candidate only. Verify board configuration and 3.3 V I²C compatibility. |
| Optional NFC controller, wiring and tokens | As needed | The handbook leaves the controller and token selection open. The complete NFC option has no verified total. |

Design inputs are the [editable carrier project](../hardware/Galaga%20Rebuild/), [assembly guide and configuration notes](handbook.md#section-adapter-pcb) and [handbook budget](handbook.md#section-budget). Catalog links identify the audited SKUs. Availability can change between lookup and assembly allocation.
