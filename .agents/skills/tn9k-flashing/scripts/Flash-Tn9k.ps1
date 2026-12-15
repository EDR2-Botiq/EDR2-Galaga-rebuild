[CmdletBinding()]
param (
    [ValidateSet('SRAM', 'Flash')]
    [string] $Target = 'SRAM',

    [switch] $Verify,

    [switch] $ScanOnly,

    [string] $FsFile,

    [string] $Frequency = '15MHz',

    [string] $ProgrammerCli = 'C:\Gowin\Gowin_V1.9.12.04_x64\Programmer\bin\programmer_cli.exe',

    [int] $CableIndex = 4,

    [string] $Device = 'GW1NR-9C'
)

$ErrorActionPreference = 'Stop'

if (-not $FsFile) {
    $FsFile = Join-Path $PSScriptRoot '..\..\..\..\fpga\tn9k\build\galaga_tn9k\impl\pnr\galaga_tn9k.fs'
}

if (-not (Test-Path -LiteralPath $ProgrammerCli -PathType Leaf)) {
    throw "Gowin programmer_cli.exe not found at: $ProgrammerCli"
}

if (-not $ScanOnly -and -not (Test-Path -LiteralPath $FsFile -PathType Leaf)) {
    throw "Bitstream (.fs) not found at: $FsFile"
}

$env:PYTHONIOENCODING = 'utf-8'

$scanOutput = & $ProgrammerCli --scan-cables F 2>&1
$scanExit = $LASTEXITCODE
$scanText = ($scanOutput | ForEach-Object { $_.ToString() }) -join "`n"
if ($scanExit -ne 0) {
    throw "programmer_cli.exe --scan-cables F failed (exit $scanExit):`n$scanText"
}

$match = [regex]::Match($scanText, 'USB Debugger A/0/(\d+)/')
if (-not $match.Success) {
    throw "No 'USB Debugger A' cable found. Check the Tang Nano 9K USB-C connection and close Gowin Programmer GUI if open.`nScan output:`n$scanText"
}

$location = [int]$match.Groups[1].Value
if ($location -eq 0) {
    throw "Tang Nano 9K BL702 debugger reported USB location:0 (Win32Error=31 / Cable failed to open via the channel). Close Gowin Programmer GUI, unplug the Tang Nano 9K USB-C cable for ~3 seconds, replug it (prefer a motherboard port over a hub), and retry."
}

Write-Host "Detected USB Debugger A at location $location ($Frequency)"

if ($ScanOnly) {
    & $ProgrammerCli --cable-index $CableIndex --location $location --frequency $Frequency --scan | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "programmer_cli.exe --scan failed with exit code $LASTEXITCODE"
    }

    & $ProgrammerCli --device $Device --cable-index $CableIndex --location $location --frequency $Frequency --operation_index 0 | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "programmer_cli.exe --operation_index 0 (Read Device Codes) failed with exit code $LASTEXITCODE"
    }

    Write-Host "Scan and IDCODE check succeeded."
    return
}

$resolvedFs = (Resolve-Path -LiteralPath $FsFile).ProviderPath

switch ("$Target`:$($Verify.IsPresent)") {
    'SRAM:False'  { $opIndex = 2; $opLabel = 'SRAM Program (volatile)' }
    'SRAM:True'   { $opIndex = 4; $opLabel = 'SRAM Program and Verify (volatile)' }
    'Flash:False' { $opIndex = 5; $opLabel = 'embFlash Erase,Program (persistent)' }
    'Flash:True'  { $opIndex = 6; $opLabel = 'embFlash Erase,Program,Verify (persistent)' }
    default       { throw "Unsupported target/verify combination: $Target / $($Verify.IsPresent)" }
}

Write-Host "Flashing $resolvedFs -> $Device via $opLabel (operation_index $opIndex)..."

& $ProgrammerCli `
    --device $Device `
    --cable-index $CableIndex `
    --location $location `
    --frequency $Frequency `
    --operation_index $opIndex `
    --fsFile $resolvedFs | Out-Host

if ($LASTEXITCODE -ne 0) {
    throw "programmer_cli.exe failed during $opLabel with exit code $LASTEXITCODE"
}

if ($Target -eq 'SRAM') {
    Write-Host "SUCCESS: Volatile SRAM programmed. Changes will be lost on power cycle."
} else {
    Write-Host "SUCCESS: Embedded Flash programmed. Configuration persists across power cycles."
}
