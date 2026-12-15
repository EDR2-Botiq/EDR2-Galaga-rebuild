[CmdletBinding()]
param (
    [Parameter(Mandatory)] [string[]] $Main,
    [Parameter(Mandatory)] [string] $Motion,
    [Parameter(Mandatory)] [string] $Sound,
    [Parameter(Mandatory)] [string] $OutputDirectory
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'RomImages.ps1')
if ($Main.Count -notin 1, 4) {
    throw 'Provide one 16 KiB main CPU image or four ordered 4 KiB main CPU ROMs.'
}
$images = @{
    'main.hex'   = Read-RomImage $Main 16384
    'motion.hex' = Read-RomImage $Motion 4096
    'sound.hex'  = Read-RomImage $Sound 4096
}
Write-RomImages $images $OutputDirectory
