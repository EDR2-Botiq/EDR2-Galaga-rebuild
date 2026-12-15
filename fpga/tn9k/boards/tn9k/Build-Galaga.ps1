[CmdletBinding()]
param (
    [string] $RomDirectory,
    [string] $BuildDirectory,
    # Path to gw_sh.exe; defaults to $env:GOWIN_SH, else the newest C:\Gowin\Gowin_V*\IDE\bin\gw_sh.exe
    [string] $GowinShell = $env:GOWIN_SH
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).ProviderPath
if (!$RomDirectory) { $RomDirectory = Join-Path $root 'ROMS\galaga' }
if (!$BuildDirectory) { $BuildDirectory = Join-Path $root 'build' }

if (-not $GowinShell) {
    $GowinShell = Get-ChildItem -Path 'C:\Gowin\Gowin_V*\IDE\bin\gw_sh.exe' -ErrorAction SilentlyContinue |
        Sort-Object { [version]($_.FullName -replace '^.*Gowin_V(\d+(\.\d+)+).*$', '$1') } -Descending |
        Select-Object -First 1 -ExpandProperty FullName
}
if (-not $GowinShell -or -not (Test-Path -LiteralPath $GowinShell -PathType Leaf)) {
    throw "Gowin CLI (gw_sh.exe) not found. Install Gowin EDA under C:\Gowin, or pass -GowinShell / set GOWIN_SH."
}
Write-Host "Using Gowin CLI: $GowinShell"

. (Join-Path $root 'tools\RomImages.ps1')
$images = Read-GalagaImages $RomDirectory

$build = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($BuildDirectory)

# Prepare all Galaga ROM and PROM hex files into a clean Gowin project directory
$projDir = Join-Path $build 'galaga_tn9k'
if (Test-Path -LiteralPath $projDir) {
    $project = Get-Item -LiteralPath $projDir -Force
    if (!$project.PSIsContainer -or $project.Parent.FullName -ne $build.TrimEnd('\', '/') -or
        ($project.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Unexpected project directory: $projDir"
    }
    Remove-Item -LiteralPath $projDir -Recurse -Force
}
Write-RomImages $images $projDir

Push-Location $build
try {
    & $GowinShell (Join-Path $PSScriptRoot 'build-galaga.tcl') | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "Gowin Galaga synthesis failed in $build" }
} finally {
    Pop-Location
}

(Get-Item -LiteralPath (Join-Path $build 'galaga_tn9k/impl/pnr/galaga_tn9k.fs')).FullName
