[CmdletBinding()]
param (
    [string] $RomDirectory = (Join-Path $PSScriptRoot '..\ROMS\galaga'),
    [Parameter(Mandatory)] [string] $OutputDirectory
)

$ErrorActionPreference = 'Stop'

function Read-Rom([string] $Path, [int] $ExpectedSize) {
    $resolvedPath = (Resolve-Path -LiteralPath $Path).ProviderPath
    $romBytes = [IO.File]::ReadAllBytes($resolvedPath)
    if ($romBytes.Length -ne $ExpectedSize) {
        throw "$Path contains $($romBytes.Length) bytes. Expected $ExpectedSize."
    }
    return ,$romBytes
}

function Write-HexFile([string] $Path, [byte[]] $Bytes) {
    $hexLines = foreach ($value in $Bytes) { $value.ToString('x2') }
    [IO.File]::WriteAllLines($Path, [string[]]$hexLines, [Text.Encoding]::ASCII)
}

$source = (Resolve-Path -LiteralPath $RomDirectory).ProviderPath
$outputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
$null = [IO.Directory]::CreateDirectory($outputPath)

# Main CPU (16 KiB): 0000-3FFF
$mainBytes = [byte[]]::new(16384)
$mainFiles = @('gg1_1b.3p', 'gg1_2b.3m', 'gg1_3.2m', 'gg1_4b.2l')
for ($i = 0; $i -lt 4; $i++) {
    $part = Read-Rom (Join-Path $source $mainFiles[$i]) 4096
    [Array]::Copy($part, 0, $mainBytes, $i * 4096, 4096)
}

# Motion CPU (4 KiB) and Sound CPU (4 KiB)
$motionBytes = Read-Rom (Join-Path $source 'gg1_5b.3f') 4096
$soundBytes  = Read-Rom (Join-Path $source 'gg1_7b.2c') 4096

# Character/Tile GFX ROM (4 KiB)
$tileGfxBytes = Read-Rom (Join-Path $source 'gg1_9.4l') 4096

# Sprite GFX ROM (8 KiB): gg1_11.4d (0000-0FFF) + gg1_10.4f (1000-1FFF)
$spriteGfxBytes = [byte[]]::new(8192)
$spr0 = Read-Rom (Join-Path $source 'gg1_11.4d') 4096
$spr1 = Read-Rom (Join-Path $source 'gg1_10.4f') 4096
[Array]::Copy($spr0, 0, $spriteGfxBytes, 0, 4096)
[Array]::Copy($spr1, 0, $spriteGfxBytes, 4096, 4096)

# PROMs
$palettePromBytes = Read-Rom (Join-Path $source 'prom-5.5n') 32
$tileClutBytes    = Read-Rom (Join-Path $source 'prom-4.2n') 256
$spriteClutBytes  = Read-Rom (Join-Path $source 'prom-3.1c') 256
$soundPromBytes   = Read-Rom (Join-Path $source 'prom-1.1d') 256
$namco54Bytes     = Read-Rom (Join-Path $source '54xx.bin') 1024

$outputs = @{
    'main.hex'         = $mainBytes
    'motion.hex'       = $motionBytes
    'sound.hex'        = $soundBytes
    'tile_gfx.hex'     = $tileGfxBytes
    'sprite_gfx.hex'   = $spriteGfxBytes
    'palette_prom.hex' = $palettePromBytes
    'tile_clut.hex'    = $tileClutBytes
    'sprite_clut.hex'  = $spriteClutBytes
    'sound_prom.hex'   = $soundPromBytes
    '54xx.hex'         = $namco54Bytes
}

foreach ($entry in $outputs.GetEnumerator()) {
    Write-HexFile (Join-Path $outputPath $entry.Key) $entry.Value
}
