# TV80 Z80 core

This directory contains Guy Hutchison’s synthesizable Verilog TV80 core, based on Daniel Wallner’s T80. The five Verilog files and MIT license are byte-for-byte copies from [upstream commit `66a131c38d05ef58b3d8c4f1507a72e6e4aa5d65`](https://github.com/hutch31/tv80/tree/66a131c38d05ef58b3d8c4f1507a72e6e4aa5d65).

Use `tv80s` as the top module with `Mode=0` and `IOWait=1` for standard Z80 operation. The synchronous wrapper advances on every rising edge of `clk`. Use a CPU-rate clock and connect the active-low memory, I/O, wait, and interrupt signals to the surrounding logic. Data enters on `di` and leaves on `dout`. For Galaga builds, define `TV80_REFRESH` for both `tv80s` and `tv80_core`. It enables the refresh bus activity and the Z80 `R` register. In the default build, `rfsh_n` stays high, `LD A,R` reads zero, and `LD R,A` has no effect.

From the workspace root, check that the core elaborates with Icarus Verilog.

```text
iverilog -g2005 -Wall -DTV80_REFRESH -t null -s tv80s rtl/third_party/tv80/tv80s.v rtl/third_party/tv80/tv80_core.v rtl/third_party/tv80/tv80_alu.v rtl/third_party/tv80/tv80_mcode.v rtl/third_party/tv80/tv80_reg.v
```

## MAME reference for Galaga

The reference is the `galaga` machine (Namco rev. B) at [MAME commit `c73201ec`](https://github.com/mamedev/mame/commit/c73201ecb503da24faa6b3492e4353b9765da9d6). The machine configuration runs all three Z80s at 3.072 MHz. The video raster uses a 6.144 MHz pixel clock, 384 clocks per line, 264 lines per frame, and starts vertical blanking at line 224. [Machine configuration](https://github.com/mamedev/mame/blob/c73201ecb503da24faa6b3492e4353b9765da9d6/src/mame/namco/galaga.cpp#L755-L821)

- Writes to `0x6820` and `0x6821` use bit 0 to enable each CPU's vertical-blank IRQ. Clearing the bit also clears the asserted line. At `0x6822`, bit 0 clear enables sound CPU NMIs at raster lines 64 and 192. At `0x6823`, bit 0 clear holds the motion and sound CPUs in reset. The watchdog is serviced at `0x6830`. [Interrupt handlers](https://github.com/mamedev/mame/blob/c73201ecb503da24faa6b3492e4353b9765da9d6/src/mame/namco/galaga.cpp#L265-L319) · [Address map](https://github.com/mamedev/mame/blob/c73201ecb503da24faa6b3492e4353b9765da9d6/src/mame/namco/galaga.cpp#L586-L601)
- The main CPU's NMI comes from the 06xx, whose memory-mapped data and control registers are at `0x7000–0x70ff` and `0x7100`. MAME models a 48 kHz base clock with a programmable divider and suppresses the first NMI pulse when starting a read. [06xx implementation](https://github.com/mamedev/mame/blob/c73201ecb503da24faa6b3492e4353b9765da9d6/src/mame/namco/namco06.cpp#L103-L224)

TV80 simulation matched the counts derived from MAME's Z80 micro-operations for the sampled instruction paths, including `NOP` (4 T-states), `LD A,(nn)` (13), `OUT (n),A` (11), conditional `JR` (7 or 12), and `LD A,(IX+d)` (19). Separate simulations checked the IM 1 vector at `0x0038`, the one-instruction delay after `EI`, and the NMI vector at `0x0066` when waking from `HALT`. Both interrupt cases pushed the expected return address and returned to it. [MAME Z80 micro-operations](https://github.com/mamedev/mame/blob/c73201ecb503da24faa6b3492e4353b9765da9d6/src/devices/cpu/z80/z80.lst) · [MAME cycle defaults](https://github.com/mamedev/mame/blob/c73201ecb503da24faa6b3492e4353b9765da9d6/src/devices/cpu/z80/z80.cpp#L908-L925)

MAME models shared RAM and interleaves the CPUs using a scheduler. The 08xx bus grants, wait-state placement, and strobe edges still require the board schematic or hardware traces for verification. [MAME scheduler configuration](https://github.com/mamedev/mame/blob/c73201ecb503da24faa6b3492e4353b9765da9d6/src/mame/namco/galaga.cpp#L796-L812) · [Original CPU schematic](https://www.jrok.com/schem/galaga_CPU_600_cleaned.pdf)
