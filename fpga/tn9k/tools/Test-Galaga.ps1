# Run the ROM-free suite by default. Boot and Full use local ROMs.
[CmdletBinding()]
param (
    [ValidateSet('Unit', 'Boot', 'Full')] [string] $Suite = 'Unit',
    [ValidateRange(1, 2000)] [int] $Frames = $(if ($Suite -eq 'Boot') { 600 } else { 12 }),
    [string] $RomDirectory
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
if ($RomDirectory) { $RomDirectory = (Resolve-Path -LiteralPath $RomDirectory).ProviderPath }

function Invoke-GalagaTest {
    param (
        [string] $Name,
        [string[]] $Sources = @('-f', 'rtl/galaga_core.f'),
        [string[]] $PlusArgs = @()
    )
    $simulation = "build/sim/$Name.vvp"
    & iverilog -g2012 -Wno-timescale -s $Name -o $simulation @Sources "sim/$Name.sv"
    if ($LASTEXITCODE -ne 0) { throw "Compilation failed for $Name." }
    & vvp -i $simulation @PlusArgs
    if ($LASTEXITCODE -ne 0) { throw "Simulation failed for $Name." }
}

Push-Location $root
try {
    $null = New-Item -ItemType Directory -Path 'build/sim' -Force
    if ($Suite -eq 'Unit') {
        Invoke-GalagaTest galaga_cpu_board_tb
        Invoke-GalagaTest galaga_credits_tb
        Invoke-GalagaTest galaga_audio_tb
        Invoke-GalagaTest crt_filter_tb -Sources @(
            'boards/tn9k/rotated_viewport.sv', 'boards/tn9k/crt_filter.sv'
        )
        Invoke-GalagaTest direct_dip_reader_tb -Sources @(
            'boards/tn9k/direct_dip_reader.sv'
        )
    } else {
        $boot = $Suite -eq 'Boot'
        $name = if ($boot) { 'galaga_rom_boot_tb' } else { 'galaga_full_tb' }
        $hex = "build/sim/$name"
        & "$PSScriptRoot/Prepare-GalagaRoms.ps1" -RomDirectory $RomDirectory -ProgramOnly:$boot -OutputDirectory $hex
        Invoke-GalagaTest $name -PlusArgs @("+rom_dir=$hex", "+frames=$Frames")
    }
} finally {
    Pop-Location
}
