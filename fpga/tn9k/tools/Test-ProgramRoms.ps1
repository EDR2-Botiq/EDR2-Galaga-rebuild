[CmdletBinding()]
param(
    [string] $RomDirectory = (Join-Path $PSScriptRoot '../ROMS/galaga'),
    [ValidateRange(1, 2000)] [int] $Frames = 12
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'RomImages.ps1')
$repo = Split-Path $PSScriptRoot -Parent
$build = Join-Path ([IO.Path]::GetTempPath()) ('acg525-rom-test-' + [guid]::NewGuid())
Write-RomImages (Read-GalagaImages $RomDirectory -ProgramOnly) $build

Push-Location $repo
try {
    $simulation = Join-Path $build 'rom_boot.vvp'
    & iverilog -g2012 -Wall -Wno-timescale -s galaga_rom_boot_tb -o $simulation `
        -f rtl/galaga_cpu_board.f sim/galaga_rom_boot_tb.sv
    if ($LASTEXITCODE -ne 0) { throw 'Could not compile the ROM boot test.' }
    & vvp -i $simulation "+rom_dir=$build" "+frames=$Frames"
    if ($LASTEXITCODE -ne 0) { throw 'The ROM boot test failed.' }
} finally {
    Pop-Location
}
