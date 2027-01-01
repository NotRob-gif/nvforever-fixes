# Gets Monster Mod Lite's creatures to spawn in NVForever.
# Reads the five spawn list scripts out of your own momod.esp and saves them as
# Script Runner files, which run after a save loads instead of at the main menu.
#
#   .\Build-SpawnLists.ps1 -Plugin "C:\...\mods\Monster Mod Lite TTW-NV\momod.esp" -Output "C:\...\mods\Monster Mod Load Fix"
#
# momod.esp is not changed. Turn the new folder on as its own mod.
param(
    [Parameter(Mandatory = $true)][string]$Plugin,
    [Parameter(Mandatory = $true)][string]$Output
)
$ErrorActionPreference = 'Stop'
$b = [IO.File]::ReadAllBytes((Resolve-Path -LiteralPath $Plugin).ProviderPath)
$text = [Text.Encoding]::GetEncoding(28591)
$scripts = @{}

# Plugin layout: the header record, then groups. Only the script group (SCPT) matters here.
$o = 24 + [BitConverter]::ToUInt32($b, 4)
while ($o -lt $b.Length) {
    $size = [BitConverter]::ToUInt32($b, $o + 4)
    if ($text.GetString($b, $o + 8, 4) -eq 'SCPT') {
        $r = $o + 24
        while ($r -lt $o + $size) {
            $end = $r + 24 + [BitConverter]::ToUInt32($b, $r + 4)
            $f = $r + 24; $name = ''; $source = ''; $big = 0
            while ($f -lt $end) {
                $type = $text.GetString($b, $f, 4)
                $len = [int][BitConverter]::ToUInt16($b, $f + 4)
                if ($type -eq 'XXXX') { $big = [BitConverter]::ToUInt32($b, $f + 6); $f += 6 + $len; continue }
                if ($big) { $len = [int]$big; $big = 0 }
                if ($type -eq 'EDID') { $name = $text.GetString($b, $f + 6, $len).TrimEnd([char]0) }
                if ($type -eq 'SCTX') { $source = $text.GetString($b, $f + 6, $len).TrimEnd([char]0) }
                $f += 6 + $len
            }
            if ($name -match '^sssSCPTFormListUpdatesMoMod([2-5]?)$') {
                $number = if ($Matches[1]) { [int]$Matches[1] } else { 1 }
                $scripts[$number] = $source
            }
            $r = $end
        }
    }
    $o += $size
}
if ($scripts.Count -ne 5) { throw "Found $($scripts.Count) of the 5 spawn list scripts. Is this Monster Mod Lite TTW-NV's momod.esp?" }

$folder = Join-Path $Output 'NVSE/plugins/scripts'
$null = New-Item -ItemType Directory -Force -Path $folder
foreach ($n in 1..5) {
    $lines = $scripts[$n] -split "`r?`n"
    $start = 0
    while ($lines[$start].Trim() -ne 'begin menumode') { $start++ }
    $last = $lines.Count - 1
    while ($lines[$last].Trim() -ne 'end') { $last-- }
    do { $last-- } while ($lines[$last].Trim() -ne 'endif')
    if ($lines[$start + 1].Trim() -ne 'if getGameRestarted') { throw "Script $n is not laid out the way this expects." }
    # Keep everything except the script name and the "begin menumode / if getGameRestarted" wrapper.
    $out = @("; Monster Mod Lite spawn lists, part $n of 5, added again after every save load.")
    $out += $lines[1..($start - 1)]
    $out += $lines[($start + 2)..($last - 1)]
    $out += "PrintToConsole `"Monster Mod spawn lists $n of 5 added`""
    [IO.File]::WriteAllText((Join-Path (Resolve-Path -LiteralPath $folder).ProviderPath "gl_NotRobMoModLists$n.txt"), ($out -join "`r`n") + "`r`n", $text)
}
Write-Host "5 spawn list files saved to $folder"
