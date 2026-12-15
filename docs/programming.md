# Programming & Flashing — Tang Nano 9K Galaga

Step-by-step contributor guide to building the Galaga bitstream from RTL + user-supplied ROMs and programming the **Sipeed Tang Nano 9K** (`GW1NR-LV9QN88PC6/I5`, device version `C`).

## Hardware Target Overview

- **FPGA**: Gowin `GW1NR-LV9QN88PC6/I5` (device version `C`, programmer target `GW1NR-9C`, JTAG IDCODE `0x1100481B`).
- **Onboard USB-JTAG Bridge**: BL702 (`USB\VID_0403&PID_6010\FACTORYAIOT_PRO`, `JTAG Debugger`), accessed in Gowin tools as cable **`USB Debugger A`** (`--cable-index 4`).
- **Boot Memory**: **Embedded Flash** (`embFlash`).

> **Important:** The Tang Nano 9K boots from its **internal Embedded Flash (`embFlash`)**, not from external SPI flash (`exFlash`). External SPI flash operations (`8`–`15`) verify cleanly, but the FPGA will **not** boot from external SPI flash.

---

## Prerequisites

1. **Gowin EDA (Windows)** — verified with `V1.9.12.04` (`C:\Gowin\Gowin_V1.9.12.04_x64\`):
   - Synthesis / P&R CLI: `C:\Gowin\Gowin_V1.9.12.04_x64\IDE\bin\gw_sh.exe`
   - Programmer GUI: `C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer.exe`
   - Programmer CLI: `C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe`
2. **MAME `galaga` ROM Set (user-supplied, git-ignored)** — place all 14 files in `fpga\tn9k\ROMS\galaga\`:
   - Main CPU: `gg1_1b.3p`, `gg1_2b.3m`, `gg1_3.2m`, `gg1_4b.2l`
   - Motion & Sound CPUs: `gg1_5b.3f`, `gg1_7b.2c`
   - Tile & Sprite GFX: `gg1_9.4l`, `gg1_10.4f`, `gg1_11.4d`
   - PROMs: `prom-5.5n`, `prom-4.2n`, `prom-3.1c`, `prom-1.1d`
   - Namco 54xx SFX MCU: `54xx.bin`
3. **USB-C Data Cable** — plugged directly into the Tang Nano 9K (avoid power-only cables and unpowered hubs).

---

## 1. Build the Bitstream

Run [`fpga/tn9k/boards/tn9k/Build-Galaga.ps1`](../fpga/tn9k/boards/tn9k/Build-Galaga.ps1) with `-Command` (or directly via `&` inside an existing PowerShell prompt):

```powershell
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass `
  -Command "& 'C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\boards\tn9k\Build-Galaga.ps1' -GowinShell 'C:\Gowin\Gowin_V1.9.12.04_x64\IDE\bin\gw_sh.exe'"
```

What this step runs:
1. Cleans `fpga\tn9k\build\galaga_tn9k\`.
2. Converts the 14 ROM/PROM/MCU files into 10 `.hex` files (`Prepare-GalagaRoms.ps1`) to be baked into FPGA BSRAM.
3. Synthesizes and places/routes `galaga_tn9k_top` (`build-galaga.tcl`, with `-bit_compress 1` and `-use_sspi_as_gpio 1`).

### Optional: Toggle Free Play vs. Coin Mode Before Building

In [`fpga/tn9k/boards/tn9k/galaga_tn9k_top.sv`](../fpga/tn9k/boards/tn9k/galaga_tn9k_top.sv) (`dip_b_l`, line 182), set the low 3 coinage bits before rebuilding:

- `wire [7:0] dip_b_l = 8'h97;` — **1 Coin / 1 Play** (current default; coin / NFC credit mode; switches 1–3 ON)
- `wire [7:0] dip_b_l = 8'h90;` — **Free Play** (switches 1–3 OFF)

See [`dip-switches.md`](dip-switches.md#how-to-set-free-play-and-switch-back-to-coin--nfc-mode) for full DIP tables, RTL internals, and hardware switch instructions.

### Build Output & Verification

- **Bitstream**: `fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.fs`
- **Resource report** (`fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.rpt.txt`) — verified baseline (`V1.9.12.04`, 2026-12-15):
  - Logic: `7,523 / 8,640` (`88%`)
  - Registers: `1,987 / 6,693` (`30%`)
  - BSRAM (18 Kb): `23 / 26` (`89%`) — watch closely if adding BRAM logic
  - DSP: `8.75 / 10` (`88%`), rPLL: `1 / 2` (`50%`)
- **Timing report** (`fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.tr`): confirm **0 setup violations** and **0 hold violations**.

---

## 2. Program via Gowin Programmer GUI

Use `C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer.exe`:

<p align="center">
  <img src="img/gowin-programmer-embflash.png" alt="Gowin Programmer Embedded Flash configuration" width="600">
</p>

1. Configure the cable as **`USB Debugger A`** at **`15 MHz`** (must be `< 25 MHz`).
2. Confirm target device is **`GW1NR-9C`**.
3. Open **Device configuration** and set **File name** to:
   `fpga/tn9k/build/galaga_tn9k/impl/pnr/galaga_tn9k.fs`
4. Choose your target memory:
   - **Persistent Embedded Flash** *(boots automatically on power-up)*:
     - **Access Mode**: `Embedded Flash Mode`
     - **Operation**: `embFlash Erase,Program` (or `embFlash Erase,Program,Verify`)
     - Leave **Retained User Flash Data** and **User Flash Initialization** unchecked.
   - **Volatile SRAM** *(fast iteration; cleared on power-cycle)*:
     - **Access Mode**: `SRAM Mode`
     - **Operation**: `SRAM Program` (or `SRAM Program,Verify`)
5. Click **Save**, then click **Program/Configure**.

---

## 3. Program via CLI (`Flash-Tn9k.ps1` and `programmer_cli.exe`)

> **Close Gowin Programmer GUI first:** `programmer.exe` holds an exclusive lock on the USB-JTAG cable.

### Option A — Helper Script ([`Flash-Tn9k.ps1`](../.agents/skills/tn9k-flashing/scripts/Flash-Tn9k.ps1))

The helper script automatically scans `--scan-cables F`, selects the detected `USB Debugger A` location, and aborts early with recovery steps if the BL702 bridge is wedged at `USB location:0`:

```powershell
# Read-only connection & IDCODE check
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass `
  -File "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\.agents\skills\tn9k-flashing\scripts\Flash-Tn9k.ps1" -ScanOnly

# Volatile SRAM Program and Verify (~6 s)
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass `
  -File "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\.agents\skills\tn9k-flashing\scripts\Flash-Tn9k.ps1" -Target SRAM -Verify

# Persistent Embedded Flash Erase, Program, and Verify (~46 s)
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass `
  -File "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\.agents\skills\tn9k-flashing\scripts\Flash-Tn9k.ps1" -Target Flash -Verify
```

### Option B — Direct `programmer_cli.exe` Commands

```powershell
$env:PYTHONIOENCODING = 'utf-8'

# 1. Scan FTDI cables (verify non-zero USB location, e.g. 13329)
& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" --scan-cables F

# 2. Read Device Codes (expects ID Code: 0x1100481B)
& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" `
  --device GW1NR-9C --cable-index 4 --frequency 15MHz --operation_index 0

# 3. Volatile SRAM Program (op 2) or SRAM Program and Verify (op 4)
& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" `
  --device GW1NR-9C --cable-index 4 --frequency 15MHz --operation_index 4 `
  --fsFile "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.fs"

# 4. Persistent Embedded Flash Erase,Program (op 5) or Erase,Program,Verify (op 6)
& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" `
  --device GW1NR-9C --cable-index 4 --frequency 15MHz --operation_index 6 `
  --fsFile "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.fs"
```

> **Do not pass `--uid FACTORYAIOT_PRO`:** `programmer_cli.exe` reads the BL702 FTDI UID as `null` (`USB Debugger A/0/13329/null`), and `--uid` only targets `Gowin USB Cable(FT2CH)`. Select the Tang Nano 9K with `--cable-index 4` (and optional non-zero `--location <loc>` from `--scan-cables F`).

### Operation Index Reference

| `--operation_index` | Operation | Target / Persistence |
|---:|---|---|
| `0` | Read Device Codes | Read-only IDCODE / Status check |
| `2` | SRAM Program | Volatile FPGA SRAM (lost on power-off) |
| `4` | SRAM Program and Verify | Volatile FPGA SRAM + readback verify |
| `5` | `embFlash Erase,Program` | Persistent internal Embedded Flash |
| `6` | `embFlash Erase,Program,Verify` | Persistent internal Embedded Flash + verify |
| `8`–`15` | `exFlash ...` | **Do not use** — Tang Nano 9K does not boot from external SPI flash |

---

## 4. Post-Flash Hardware Verification

Check the board immediately after programming:

- **Onboard Active-Low LEDs** (`led_n[0..5]`, pins `10, 11, 13, 14, 15, 16`):
  - **LED0 (pin 10)**: Solid ON → `pll_locked` (27 MHz → 135 MHz rPLL locked).
  - **LED5 (pin 16)**: ~1 Hz blink → `vblank_div[5]` heartbeat (Galaga video loop alive).
  - **LED1–LED4 (pins 11, 13, 14, 15)**: Light while Left, Right, Fire, or Coin/Start are active.
- **Onboard Buttons**:
  - **S1 (pin 4)**: Soft Reset Galaga core.
  - **S2 (pin 3)**: Auto Insert Coin + Start 1P.
- **HDMI Output**: `720×480p59.94` (4:3, 2× rotated Galaga viewport) with `48 kHz` embedded stereo PCM audio. The prototype RTL currently defaults to **1 Coin / 1 Play** (`dip_b = 8'h97`; set `8'h90` for Free Play).
- **Persistence Check** *(after `embFlash` programming)*: Unplug USB power, wait a couple of seconds, replug, and confirm `LED0` stays solid ON and `LED5` resumes blinking without re-flashing.

---

## 5. Troubleshooting

| Symptom / Error | Cause | Fix |
|---|---|---|
| `Searching the USB cable which unique id is FACTORYAIOT_PRO.` → `Error: Cable failed to open via the channel.` | `programmer_cli.exe` reads the BL702 UID as `null` (`USB Debugger A/0/<loc>/null`), and `--uid` only works for `Gowin USB Cable(FT2CH)`. | Omit `--uid`; select the board with `--cable-index 4` (plus optional non-zero `--location` from `--scan-cables F`) or use `Flash-Tn9k.ps1`. |
| `Error: Cable failed to open via the channel.` and `USB Debugger A/0/0/null` (`USB location:0`) | Onboard BL702 USB-JTAG bridge is wedged (`Win32Error=31`, `ERROR_GEN_FAILURE` on D2XX `CreateFile`, even if the UART COM port still opens). | Close Gowin Programmer GUI, unplug the Tang Nano 9K USB-C cable for ~3 s, and replug (prefer a motherboard USB port over a hub). Re-run `--scan-cables F` and verify a non-zero location (e.g., `13329`). If needed, reinstall FTDI drivers or run `GowinUSBCableDriverV5_for_win7+.exe` from `Programmer\driver\`. |
| Board verifies during flash, then does nothing after power cycle | Programmed external SPI flash (`exFlash`, ops `8`–`15`) instead of Embedded Flash (`embFlash`). | Re-flash using **Embedded Flash Mode** (`--operation_index 5` or `6`). |
| `embFlash` write fails with default cable | Omitted `--cable-index 4`; default `Gowin USB Cable(FT2CH)` at `2.5MHz` fails embedded-flash writes. | Explicitly pass `--cable-index 4 --frequency 15MHz` (or select `USB Debugger A` @ `15 MHz` in GUI). |
| `programmer_cli.exe` crashes with `surrogateescape` error | Python stdout/stderr encoding issue in Gowin's bundled Python. | Set `$env:PYTHONIOENCODING = 'utf-8'` before running `programmer_cli.exe`. |
| `programmer_cli.exe` rejects `--frequency 15000000` | Gowin `V1.9.12.04` requires unit-suffixed frequency strings. | Use `15MHz`, `10MHz`, `2.5MHz`, etc. (`< 25MHz` for `embFlash`). |
| `--scan-cables L` shows `Gowin USB Cable(WINUSB)` | Another WinUSB JTAG probe (such as an Anlogic `AL-LINK-FT`) is also plugged in. | Ignore `--scan-cables L`; the Tang Nano 9K uses FTDI (`--scan-cables F`, `USB Debugger A`, `--cable-index 4`). |
| `Build-Galaga.ps1` fails with `Join-Path : Cannot bind argument to parameter 'Path' because it is an empty string` | PowerShell 5.1 `-File` leaves `$PSScriptRoot` empty inside `param()` defaults. | Invoke with `powershell.exe -Command "& '...\Build-Galaga.ps1' ..."` or run `& "...\Build-Galaga.ps1"` directly inside PowerShell. |
