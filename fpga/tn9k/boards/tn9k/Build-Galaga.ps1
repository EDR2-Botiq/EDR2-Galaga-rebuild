[CmdletBinding()]
param (
    [string] $RomDirectory = (Join-Path $PSScriptRoot '..\..\ROMS\galaga'),
    [string] $BuildDirectory = (Join-Path $PSScriptRoot '..\..\build'),
    # Path to gw_sh.exe; defaults to $env:GOWIN_SH, else the newest C:\Gowin\Gowin_V*\IDE\bin\gw_sh.exe
    [string] $GowinShell = $env:GOWIN_SH
)

$ErrorActionPreference = 'Stop'

if (-not $GowinShell) {
    $GowinShell = Get-ChildItem -Path 'C:\Gowin\Gowin_V*\IDE\bin\gw_sh.exe' -ErrorAction SilentlyContinue |
        Sort-Object { [version]($_.FullName -replace '^.*Gowin_V(\d+(\.\d+)+).*$', '$1') } -Descending |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $GowinShell -or -not (Test-Path -LiteralPath $GowinShell -PathType Leaf)) {
    throw "Gowin CLI (gw_sh.exe) not found. Install Gowin EDA under C:\Gowin, or pass -GowinShell / set GOWIN_SH."
}
$gowin = $GowinShell
Write-Host "Using Gowin CLI: $gowin"

$romFiles = @('gg1_1b.3p', 'gg1_2b.3m', 'gg1_3.2m', 'gg1_4b.2l', 'gg1_5b.3f', 'gg1_7b.2c', 'gg1_9.4l',
    'gg1_10.4f', 'gg1_11.4d', 'prom-5.5n', 'prom-4.2n', 'prom-3.1c', 'prom-1.1d', '54xx.bin')
$missing = $romFiles | Where-Object { -not (Test-Path -LiteralPath (Join-Path $RomDirectory $_) -PathType Leaf) }
if ($missing) {
    throw "Missing Galaga ROM files in ${RomDirectory}: $($missing -join ', '). Unzip the MAME 'galaga' set there."
}

$build = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($BuildDirectory)
$null = [IO.Directory]::CreateDirectory($build)

# Prepare all Galaga ROM and PROM hex files into a clean Gowin project directory
$projDir = Join-Path $build 'galaga_tn9k'
if (Test-Path -LiteralPath $projDir) {
    Remove-Item -LiteralPath $projDir -Recurse -Force
}
$prepScript = Join-Path $PSScriptRoot '..\..\tools\Prepare-GalagaRoms.ps1'
& $prepScript -RomDirectory $RomDirectory -OutputDirectory $projDir

Push-Location $build
try {
    & $gowin (Join-Path $PSScriptRoot 'build-galaga.tcl') | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "Gowin Galaga synthesis failed in $build" }
} finally {
    Pop-Location
}

(Get-Item -LiteralPath (Join-Path $build 'galaga_tn9k/impl/pnr/galaga_tn9k.fs')).FullName
