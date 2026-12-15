---
name: tn9k-flashing
description: >-
  Use this skill whenever preparing Galaga ROM hex files, building bitstreams,
  or flashing volatile SRAM or persistent embedded flash on the Sipeed Tang
  Nano 9K (GW1NR-LV9QN88PC6/I5 / GW1NR-9C) in this repository using
  Build-Galaga.ps1, Gowin EDA (gw_sh.exe), Gowin Programmer GUI
  (programmer.exe), programmer_cli.exe, or scripts/Flash-Tn9k.ps1.
---

# Sipeed Tang Nano 9K (`GW1NR-9C`) Build & Flashing Skill

Verified hardware workflows, exact absolute tool paths, and troubleshooting for building and flashing **SRAM** (volatile) or **Embedded Flash** (persistent) on the **Sipeed Tang Nano 9K** (`GW1NR-LV9QN88PC6/I5`, device version `C`) in `EDR2-Galaga-rebuild`.

---

## 1. Absolute Tool Paths & Hardware Essentials (Windows)

Always invoke tools using their full absolute paths (do not rely on `PATH`):

- **Gowin EDA CLI (`gw_sh.exe`)**: `C:\Gowin\Gowin_V1.9.12.04_x64\IDE\bin\gw_sh.exe`
- **Gowin Programmer GUI (`programmer.exe`)**: `C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer.exe`
- **Gowin Programmer CLI (`programmer_cli.exe`)**: `C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe`
- **PowerShell**: `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe`
- **Build Entry Script**: `C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\boards\tn9k\Build-Galaga.ps1`
- **Build Tcl Script**: `C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\boards\tn9k\build-galaga.tcl`
- **Flashing Helper Script**: `C:\Users\teren\source\repos\EDR2-Galaga-rebuild\.agents\skills\tn9k-flashing\scripts\Flash-Tn9k.ps1`

*(If running on another workstation with a different Gowin release such as `C:\Gowin\Gowin_V1.9.11.03_Education_x64\Programmer\bin\programmer_cli.exe`, verify the installed directory under `C:\Gowin\` first and pass `-GowinShell` / `-ProgrammerCli` explicitly.)*

### Board & JTAG Hardware Essentials
- **FPGA Part**: `GW1NR-LV9QN88PC6/I5`, device version `C` (`--device GW1NR-9C`, JTAG IDCODE `0x1100481B`).
- **USB-JTAG Bridge**: Onboard BL702 (`USB\VID_0403&PID_6010\FACTORYAIOT_PRO`, `JTAG Debugger`, `FTDIBUS` driver `2.12.36.20`), accessed as cable **`USB Debugger A`** (`--cable-index 4`).
- **Co-Attached Probe Warning**: If another WinUSB JTAG probe (such as an Anlogic AL-LINK-FT `USB\VID_0403&PID_6042`) is plugged into the PC, `--scan-cables L` lists it as `Gowin USB Cable(WINUSB)` — that is **not** the Tang Nano 9K.
- **Key Tcl Options** (`fpga/tn9k/boards/tn9k/build-galaga.tcl`):
  - `-bit_compress 1`
  - `-bit_security 0`
  - `-use_sspi_as_gpio 1` (the board boots from embedded flash, releasing dual-purpose SSPI pins 54–56 for general I/O)

---

## 2. Bitstream Build (`Build-Galaga.ps1`)

### Required ROMs
All 14 MAME `galaga` ROM/PROM/MCU files must exist in `C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\ROMS\galaga\` (git-ignored):

- Main CPU: `gg1_1b.3p`, `gg1_2b.3m`, `gg1_3.2m`, `gg1_4b.2l`
- Motion / Sound CPU: `gg1_5b.3f`, `gg1_7b.2c`
- GFX ROMs: `gg1_9.4l`, `gg1_10.4f`, `gg1_11.4d`
- PROMs: `prom-5.5n`, `prom-4.2n`, `prom-3.1c`, `prom-1.1d`
- Namco 54xx SFX MCU: `54xx.bin`

### Build Command
```powershell
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass `
  -Command "& 'C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\boards\tn9k\Build-Galaga.ps1' -GowinShell 'C:\Gowin\Gowin_V1.9.12.04_x64\IDE\bin\gw_sh.exe'"
```

*(Inside an existing PowerShell session, `& "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\boards\tn9k\Build-Galaga.ps1" -GowinShell "C:\Gowin\Gowin_V1.9.12.04_x64\IDE\bin\gw_sh.exe"` also works directly.)*

What this performs:
1. Deletes and recreates `fpga\tn9k\build\galaga_tn9k\`.
2. Runs `fpga\tn9k\tools\Prepare-GalagaRoms.ps1` to generate the 10 `.hex` files (`main.hex`, `motion.hex`, `sound.hex`, `tile_gfx.hex`, `sprite_gfx.hex`, `palette_prom.hex`, `tile_clut.hex`, `sprite_clut.hex`, `sound_prom.hex`, `54xx.hex`) baked into BSRAM.
3. Invokes `gw_sh.exe` on `fpga\tn9k\boards\tn9k\build-galaga.tcl` (`run all`).

### Build Output & Verification
- **Bitstream**: `C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.fs`
- Verify the `.fs` file timestamp is fresh.
- Check `fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.rpt.txt` for resource fit — watch **BSRAM** closely (verified baseline 2026-12-15: `23/26 = 89%`, Logic `7465/8640 = 87%`, Registers `1987/6693 = 30%`, DSP `8.75/10 = 88%`).
- Check `fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.tr` to confirm **0 setup violations and 0 hold violations**.

---

## 3. Quick Flashing via Helper Script (`scripts/Flash-Tn9k.ps1`)

Use [Flash-Tn9k.ps1](./scripts/Flash-Tn9k.ps1) to auto-detect the BL702 USB location, fail fast if `USB location:0` (wedged bridge) occurs, and flash **SRAM** or **Embedded Flash** (both `-Target SRAM -Verify` and `-Target Flash -Verify` verified end-to-end on hardware, 2026-12-15):

```powershell
# 1. Read-only connection & IDCODE check
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass `
  -File "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\.agents\skills\tn9k-flashing\scripts\Flash-Tn9k.ps1" -ScanOnly

# 2. Flash volatile SRAM (fast iteration; lost on power cycle; add -Verify to use op 4)
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass `
  -File "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\.agents\skills\tn9k-flashing\scripts\Flash-Tn9k.ps1" -Target SRAM

# 3. Flash persistent Embedded Flash (boots on power-up; add -Verify to use op 6)
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass `
  -File "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\.agents\skills\tn9k-flashing\scripts\Flash-Tn9k.ps1" -Target Flash -Verify
```

Pass `-FsFile "<path>"` to flash a custom `.fs` file or `-Frequency "10MHz"` to step down JTAG clock speed.

---

## 4. Direct CLI Flashing (`programmer_cli.exe`) — SRAM & Embedded Flash

`programmer_cli.exe` works directly from the repository root (no working-directory change required) as long as `$env:PYTHONIOENCODING = 'utf-8'` is set and Gowin Programmer GUI (`programmer.exe`) is closed. Verified end-to-end on Tang Nano 9K (`--cable-index 4 --frequency 15MHz`, 2026-12-15) for both volatile SRAM and persistent Embedded Flash.

```powershell
$env:PYTHONIOENCODING = 'utf-8'

# Scan FTDI cables (confirm non-zero USB location, e.g. 13329)
& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" --scan-cables F

# Read Device Codes (IDCODE check: expects 0x1100481B)
& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" `
  --device GW1NR-9C --cable-index 4 --frequency 15MHz --operation_index 0

# Volatile SRAM Program (op 2; use op 4 for SRAM Program and Verify)
& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" `
  --device GW1NR-9C --cable-index 4 --frequency 15MHz --operation_index 2 `
  --fsFile "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.fs"

# Persistent Embedded Flash Erase,Program (op 5; use op 6 for Erase,Program,Verify)
& "C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe" `
  --device GW1NR-9C --cable-index 4 --frequency 15MHz --operation_index 5 `
  --fsFile "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.fs"
```

### Operation Index Quick Reference
- `0`: Read Device Codes
- `2`: SRAM Program (volatile)
- `4`: SRAM Program and Verify (volatile)
- `5`: `embFlash Erase,Program` (persistent)
- `6`: `embFlash Erase,Program,Verify` (persistent)

> [!IMPORTANT]
> **Do NOT use external SPI flash operations (`8`–`15`, `exFlash`)**: Tang Nano 9K boots from **Embedded Flash** (`embFlash`). `exFlash` operations verify cleanly, but the board does not boot from external SPI flash.

### CLI Flag Notes
- **`--frequency` syntax**: Gowin V1.9.12.04 requires `MHz` suffix strings (`15MHz`, `10MHz`, `2.5MHz`, etc.; must be `< 25MHz` for embedded flash), **not** raw Hz integers like `15000000`.
- **`--location`**: Optional when only one `USB Debugger A` is attached, or pass the non-zero location from `--scan-cables F` (e.g., `--location 13329`). Never pass `--location 0` (treated as `None`).
- **Never pass `--uid` (e.g., `--uid FACTORYAIOT_PRO`)**: Even though Windows PnP shows USB serial `FACTORYAIOT_PRO`, `programmer_cli.exe` reads the BL702 FTDI UID as `null` (`USB Debugger A/0/13329/null`), and `--uid` only targets `Gowin USB Cable(FT2CH)`. Always select the cable with `--cable-index 4` (and optional non-zero `--location <loc>`).

---

## 5. GUI Flashing (`programmer.exe`) — SRAM & Embedded Flash

Use `C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer.exe` (verified working; see [gowin-programmer-embflash.png](../../../docs/img/gowin-programmer-embflash.png)):

1. Set Cable to **`USB Debugger A`** at **`15 MHz`** (`< 25 MHz`).
2. Confirm Device is **`GW1NR-9C`**.
3. Open Device Configuration and set **File name** to:
   `C:/Users/teren/source/repos/EDR2-Galaga-rebuild/fpga/tn9k/build/galaga_tn9k/impl/pnr/galaga_tn9k.fs`
4. Choose target mode:
   - **Volatile SRAM**: **Access Mode** = `SRAM Mode`, **Operation** = `SRAM Program` (or `SRAM Program,Verify`).
   - **Persistent Embedded Flash**: **Access Mode** = `Embedded Flash Mode`, **Operation** = `embFlash Erase,Program` (or `embFlash Erase,Program,Verify`). Leave **Retained User Flash Data** and **User Flash Initialization** unchecked.
5. Click **Save**, then click **Program/Configure**.

---

## 6. Troubleshooting & Verified Pitfalls

- **`Error: Cable failed to open via the channel.` with `USB Debugger A/0/0/null` (`USB location:0`)**:
  - **Cause** (verified on this workstation): The Tang Nano 9K's onboard BL702 USB-JTAG bridge can enter a wedged state where `COM47` still opens, but FTDI D2XX `CreateFile` fails with `Win32Error=31` (`ERROR_GEN_FAILURE`), causing `FT_GetDeviceInfoDetail` to report `locId=0, ser=''` and `FT_Open` to fail with status `3`.
  - **Fix**: Close Gowin Programmer GUI, unplug the Tang Nano 9K USB-C cable for ~3 seconds, and replug it. Run `--scan-cables F` and verify a **non-zero** USB location (e.g., `USB location:13329`). If it still reports `0`, bypass any USB hub and plug directly into a motherboard USB port, or verify the FTDI driver in Device Manager.
- **`Searching the USB cable which unique id is FACTORYAIOT_PRO.` → `Error: Cable failed to open via the channel.`**:
  - **Cause**: `programmer_cli.exe` sees the BL702 UID as `null` (`USB Debugger A/0/13329/null`), and `--uid` only works with `Gowin USB Cable(FT2CH)`.
  - **Fix**: Remove `--uid`; identify the Tang Nano 9K using `--cable-index 4` (plus optional non-zero `--location` from `--scan-cables F`) or use [Flash-Tn9k.ps1](./scripts/Flash-Tn9k.ps1).
- **PowerShell 5.1 `-File` `$PSScriptRoot` quirk**: Calling `powershell.exe -File "...\Build-Galaga.ps1"` can fail with `Join-Path : Cannot bind argument to parameter 'Path' because it is an empty string` because `$PSScriptRoot` is empty inside `param()` defaults. Use `powershell.exe -Command "& '...\Build-Galaga.ps1' ..."` or invoke `& "...\Build-Galaga.ps1"` directly inside PowerShell.
- **Exclusive USB handle**: Always close Gowin Programmer GUI (`programmer.exe`) before running `programmer_cli.exe` or `Flash-Tn9k.ps1`.
- **Default cable failure**: Do not omit `--cable-index 4` (`Gowin USB Cable(FT2CH)` at `2.5MHz` fails embedded-flash writes).
- **`surrogateescape` crash**: Always set `$env:PYTHONIOENCODING = 'utf-8'` before running `programmer_cli.exe`.

---

## 7. Post-Flash Hardware Verification

Verify the flashed bitstream on the Tang Nano 9K using the onboard active-low LEDs (`led_n[0..5]`, pins `10, 11, 13, 14, 15, 16`), buttons, and HDMI output:

- **LED0 (pin 10)**: Solid ON -> `pll_locked` (27 MHz -> 135 MHz rPLL locked).
- **LED5 (pin 16)**: ~1 Hz blink -> `vblank_div[5]` heartbeat (Galaga video timing loop alive).
- **LED1–LED4 (pins 11, 13, 14, 15)**: Active while pressing Left, Right, Fire, or Coin/Start.
- **Onboard Buttons**:
  - `S1` (pin 4): Soft Reset Galaga core.
  - `S2` (pin 3): Auto Insert Coin + Start 1P.
- **HDMI Output**: `720x480p59.94` (4:3, 2x rotated Galaga viewport) with `48 kHz` stereo PCM HDMI audio.
- **Persistence Check** (after `Flash` / `embFlash` programming): Unplug and replug USB power, then confirm `LED0` stays solid ON and `LED5` resumes blinking without re-flashing.
