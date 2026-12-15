# Read and validate complete images before updating any output files.
function Read-RomImage([string[]] $Paths, [int] $Size) {
    $partSize = $Size / $Paths.Count
    $image = [byte[]]::new($Size)
    $offset = 0
    foreach ($path in $Paths) {
        $bytes = [IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $path).ProviderPath)
        if ($bytes.Length -ne $partSize) {
            throw "$path contains $($bytes.Length) bytes. Expected $partSize."
        }
        [Array]::Copy($bytes, 0, $image, $offset, $bytes.Length)
        $offset += $bytes.Length
    }
    return ,$image
}

function Read-GalagaImages([string] $RomDirectory, [switch] $ProgramOnly) {
    $layout = [ordered]@{
        'main.hex'   = @(16384, 'gg1_1b.3p', 'gg1_2b.3m', 'gg1_3.2m', 'gg1_4b.2l')
        'motion.hex' = @(4096, 'gg1_5b.3f')
        'sound.hex'  = @(4096, 'gg1_7b.2c')
    }
    if (!$ProgramOnly) {
        $layout['tile_gfx.hex']     = @(4096, 'gg1_9.4l')
        $layout['sprite_gfx.hex']   = @(8192, 'gg1_11.4d', 'gg1_10.4f')
        $layout['palette_prom.hex'] = @(32, 'prom-5.5n')
        $layout['tile_clut.hex']    = @(256, 'prom-4.2n')
        $layout['sprite_clut.hex']  = @(256, 'prom-3.1c')
        $layout['sound_prom.hex']   = @(256, 'prom-1.1d')
        $layout['54xx.hex']         = @(1024, '54xx.bin')
    }

    $images = @{}
    $missing = @()
    foreach ($entry in $layout.GetEnumerator()) {
        $size, $files = $entry.Value
        $paths = foreach ($file in $files) {
            $path = Join-Path $RomDirectory $file
            if (!(Test-Path -LiteralPath $path -PathType Leaf)) { $missing += $file }
            $path
        }
        if (!$missing) { $images[$entry.Key] = Read-RomImage $paths $size }
    }
    if ($missing) {
        throw "Missing Galaga ROM files in ${RomDirectory}: $($missing -join ', '). Unzip the MAME 'galaga' set there."
    }
    return $images
}

function Write-RomImages([hashtable] $Images, [string] $OutputDirectory) {
    $outputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
    $null = [IO.Directory]::CreateDirectory($outputPath)
    foreach ($entry in $Images.GetEnumerator()) {
        $hexLines = foreach ($value in $entry.Value) { $value.ToString('x2') }
        [IO.File]::WriteAllLines((Join-Path $outputPath $entry.Key), [string[]]$hexLines, [Text.Encoding]::ASCII)
    }
}
