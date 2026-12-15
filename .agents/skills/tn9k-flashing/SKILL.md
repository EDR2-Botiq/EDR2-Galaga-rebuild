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

The [ROM list](../../../fpga/tn9k/ROMS/galaga/README.md) defines the user-supplied inputs. The build reads and validates the files using `tools/RomImages.ps1` before replacing the project output. See [programming and troubleshooting](../../../docs/programming.md) for the contributor workflow.
### Build Command
```powershell
& "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ExecutionPolicy Bypass `
  -Command "& 'C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\boards\tn9k\Build-Galaga.ps1' -GowinShell 'C:\Gowin\Gowin_V1.9.12.04_x64\IDE\bin\gw_sh.exe'"
```

*(Inside an existing PowerShell session, `& "C:\Users\teren\source\repos\EDR2-Galaga-rebuild\fpga\tn9k\boards\tn9k\Build-Galaga.ps1" -GowinShell "C:\Gowin\Gowin_V1.9.12.04_x64\IDE\bin\gw_sh.exe"` also works directly.)*

Confirm `fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.fs` is fresh. Inspect the adjacent `.rpt.txt` and `.tr` reports for resource fit and zero setup and hold violations. Compare with the [current 720p results](../../../fpga/tn9k/README.md#resource-utilization-gw1nr-lv9qn88pc6i5). With a custom build directory pass the absolute bitstream path to `-FsFile`.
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

## 4. Programming checks and troubleshooting

Close the Gowin Programmer GUI before using the CLI. Verify the scan shows the expected USB bridge and device ID. Use `-Target SRAM -Verify` for volatile programming or `-Target Flash -Verify` for persistent embedded flash. Never use external SPI flash operations 8 through 15 for the boot image.

For manual CLI and GUI instructions, operation indices and BL702 recovery see the [programming guide](../../../docs/programming.md). If the bridge reports location 0, close the GUI, disconnect USB-C for three seconds, reconnect and rescan. Verify a nonzero location before retrying.

## 5. After programming

Check the programmer result and follow the [board checklist](../../../docs/programming.md#4-post-flash-hardware-verification) for the LEDs, 720p60 HDMI video, audio, S1, S2 and persistence. Distinguish flash readback verification from physical testing.
