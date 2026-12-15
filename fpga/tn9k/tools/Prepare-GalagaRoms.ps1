[CmdletBinding()]
param (
    [string] $RomDirectory = (Join-Path $PSScriptRoot '..\ROMS\galaga'),
    [Parameter(Mandatory)] [string] $OutputDirectory
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'RomImages.ps1')
Write-RomImages (Read-GalagaImages $RomDirectory) $OutputDirectory
