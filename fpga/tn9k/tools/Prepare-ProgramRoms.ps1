[CmdletBinding()]
param (
    [Parameter(Mandatory)] [string[]] $Main,
    [Parameter(Mandatory)] [string] $Motion,
    [Parameter(Mandatory)] [string] $Sound,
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

switch ($Main.Count) {
    1 { $mainBytes = Read-Rom $Main[0] 16384 }
    4 {
        $mainBytes = [byte[]]::new(16384)
        for ($index = 0; $index -lt 4; $index++) {
            $part = Read-Rom $Main[$index] 4096
            [Array]::Copy($part, 0, $mainBytes, $index * 4096, 4096)
        }
    }
    default { throw 'Provide one 16 KiB main CPU image or four ordered 4 KiB main CPU ROMs.' }
}

$motionBytes = Read-Rom $Motion 4096
$soundBytes = Read-Rom $Sound 4096
$outputPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
$null = [IO.Directory]::CreateDirectory($outputPath)

foreach ($image in @{'main.hex' = $mainBytes; 'motion.hex' = $motionBytes; 'sound.hex' = $soundBytes}.GetEnumerator()) {
    $hexLines = foreach ($value in $image.Value) { $value.ToString('x2') }
    [IO.File]::WriteAllLines((Join-Path $outputPath $image.Key), [string[]]$hexLines, [Text.Encoding]::ASCII)
}
