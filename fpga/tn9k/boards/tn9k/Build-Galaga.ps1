[CmdletBinding()]
param (
    [string] $RomDirectory = (Join-Path $PSScriptRoot '..\..\ROMS\galaga'),
    [string] $BuildDirectory = (Join-Path $PSScriptRoot '..\..\build')
)

$ErrorActionPreference = 'Stop'

$gowin = 'C:\Gowin\Gowin_V1.9.12.04_x64\IDE\bin\gw_sh.exe'
if (-not (Test-Path -LiteralPath $gowin -PathType Leaf)) {
    throw "Gowin CLI not found at $gowin"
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
