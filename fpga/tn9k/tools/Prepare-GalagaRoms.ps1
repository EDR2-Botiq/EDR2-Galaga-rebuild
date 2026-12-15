[CmdletBinding(DefaultParameterSetName = 'Directory')]
param (
    [Parameter(ParameterSetName = 'Directory')] [string] $RomDirectory,
    [Parameter(ParameterSetName = 'Directory')] [switch] $ProgramOnly,
    [Parameter(Mandatory, ParameterSetName = 'Files')] [string[]] $Main,
    [Parameter(Mandatory, ParameterSetName = 'Files')] [string] $Motion,
    [Parameter(Mandatory, ParameterSetName = 'Files')] [string] $Sound,
    [Parameter(Mandatory)] [string] $OutputDirectory
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'RomImages.ps1')
if ($PSCmdlet.ParameterSetName -eq 'Files') {
    if ($Main.Count -notin 1, 4) {
        throw 'Provide one 16 KiB main CPU image or four ordered 4 KiB main CPU ROMs.'
    }
    $images = @{
        'main.hex'   = Read-RomImage $Main 16384
        'motion.hex' = Read-RomImage $Motion 4096
        'sound.hex'  = Read-RomImage $Sound 4096
    }
} else {
    if (!$RomDirectory) { $RomDirectory = Join-Path $PSScriptRoot '..\ROMS\galaga' }
    $images = Read-GalagaImages $RomDirectory -ProgramOnly:$ProgramOnly
}
Write-RomImages $images $OutputDirectory
