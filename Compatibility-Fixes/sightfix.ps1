# NotRob Sight Fix for NVForever 0.9.2 on Windows (2026-12-21)
#
# What it changes: 93 bytes of nvforever.exe, nothing else.
# NVForever remembers where the gun was held and lines the sights up on that while you shoot.
# It remembered the gun even while it was still coming up from the hip, so shooting right
# after aiming left the sights off center. Now it only remembers the gun once it is fully up.
#
# The game file is checked before and after, and the original is kept next to it as
# nvforever.exe.original. Run "Undo sight fix.cmd" to go back.
#
# Put this file and both .cmd files in the folder that has nvforever.exe.

param([string]$Mode = 'apply')

$ErrorActionPreference = 'Stop'
$dir      = $PSScriptRoot
$exe      = Join-Path $dir 'nvforever.exe'
$backup   = Join-Path $dir 'nvforever.exe.original'
$temp     = Join-Path $dir 'nvforever.exe.tmp'
$origHash = 'CD29A9892C20450C5A2C66AA7904E3F2CCD3107482BB8A577D295EEEDCA0E1F3'
$newHash  = 'F99285B9D9B1184492A0A055BDBED98CC8AA0AC1EE363CA1C5E5FD13ED5DB42C'
$offset   = 1670876
$newHex   = '31c981bdac02000077be7f3f0f9dc18948f0f3440f1170f4f3440f1140f8f3440f109590050000f3440f1150fc8b8d08030000894808488b8d00030000488908f3440f11780cf3440f116010f30f116014660f1f8400000000000f1f00'

function Get-Sha([string]$path) {
    return (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
}

function Stop-Here([string]$message, [int]$code) {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
    Write-Host $message
    exit $code
}

$touched = $false
try {
    if (Get-Process -Name 'nvforever' -ErrorAction SilentlyContinue) {
        Stop-Here 'NVForever is still running. Quit the game, then run this again. Nothing was changed.' 1
    }
    if (-not (Test-Path -LiteralPath $exe)) {
        Stop-Here "Could not find $exe. Put these files in the folder that has nvforever.exe. Nothing was changed." 1
    }

    Write-Host 'Checking the game file...'
    $now = Get-Sha $exe

    if ($Mode -eq 'undo') {
        if ($now -eq $origHash) {
            Stop-Here 'The original game file is already in place. Nothing to undo.' 0
        }
        if (-not (Test-Path -LiteralPath $backup)) {
            Stop-Here 'The backup nvforever.exe.original is missing. Nothing was changed.' 1
        }
        if ((Get-Sha $backup) -ne $origHash) {
            Stop-Here 'The backup does not match the original game file. Nothing was changed.' 1
        }
        Copy-Item -LiteralPath $backup -Destination $temp -Force
        $want = $origHash
        $done = 'Done. The original game file is back.'
    }
    else {
        if ($now -eq $newHash) {
            Stop-Here 'The sight fix is already in. Nothing to do.' 0
        }
        if ($now -ne $origHash) {
            Stop-Here 'This is not the NVForever 0.9.2 file the fix was made for. Nothing was changed.' 1
        }
        if (-not (Test-Path -LiteralPath $backup)) {
            Write-Host 'Saving a backup...'
            Copy-Item -LiteralPath $exe -Destination $backup
        }
        if ((Get-Sha $backup) -ne $origHash) {
            Stop-Here 'The backup copy did not come out right. Nothing was changed.' 1
        }
        Copy-Item -LiteralPath $exe -Destination $temp -Force
        $count = [int]($newHex.Length / 2)
        $bytes = New-Object 'System.Byte[]' $count
        for ($i = 0; $i -lt $count; $i++) {
            $bytes[$i] = [System.Convert]::ToByte($newHex.Substring($i * 2, 2), 16)
        }
        $file = [System.IO.File]::Open($temp, [System.IO.FileMode]::Open, [System.IO.FileAccess]::ReadWrite)
        try {
            $null = $file.Seek($offset, [System.IO.SeekOrigin]::Begin)
            $file.Write($bytes, 0, $count)
        }
        finally {
            $file.Close()
        }
        $want = $newHash
        $done = 'Done. The sight fix is in. Start the game like normal.'
    }

    if ((Get-Sha $temp) -ne $want) {
        Stop-Here 'The new file did not pass its check. Nothing was changed.' 1
    }
    $touched = $true
    Copy-Item -LiteralPath $temp -Destination $exe -Force
    if ((Get-Sha $exe) -ne $want) {
        Copy-Item -LiteralPath $backup -Destination $exe -Force
        Stop-Here 'The game file did not pass its last check, so the original was put back.' 1
    }
    Stop-Here $done 0
}
catch {
    Write-Host ('Stopped by an error: ' + $_.Exception.Message)
    if ($touched) {
        Write-Host 'The game file may be incomplete. Run "Undo sight fix.cmd" before you play.'
    }
    else {
        Write-Host 'Your game file was not changed.'
    }
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
    exit 1
}
