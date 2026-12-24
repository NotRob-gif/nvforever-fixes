# Gives kNVSE weapon animations plain file names, so NVForever will use them.
# NVForever skips a file like "2hlAim v1.9.kf". It has to be called "2hlAim.kf".
#
#   .\Copy-AnimNames.ps1 -Source "C:\...\mods\Another Millenia" -Output "C:\...\mods\Another Millenia - Anim Names"
#
# The original files are not changed. Turn the new folder on as its own mod.
param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Output
)
$ErrorActionPreference = 'Stop'
$Source = (Resolve-Path -LiteralPath $Source).ProviderPath.TrimEnd('\', '/')
$root = Join-Path $Source 'meshes/AnimGroupOverride'
if (-not (Test-Path -LiteralPath $root)) { throw "No meshes\AnimGroupOverride folder in $Source" }

# A clip name the game knows, then whatever the mod author added after it.
$pattern = '^(?<clip>(sneak)?(h2h|1hm|2hm|1hp|2hr|2ha|2hh|2hl|1gt|1md|1lm)' +
    '(aim|equip|unequip|attack(left|right|loop|spin2?|throw\d?|[3-9])|reload[a-z](start)?|jam[a-z]|handgrip[1-6])' +
    '(is)?(up|down)?)(?<extra>[\s_].*)?$'

$found = foreach ($file in Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.kf') {
    if ($file.BaseName -notmatch $pattern) { continue }
    $clip = $Matches['clip']
    $extra = [string]$Matches['extra']
    if ($extra -match 'partial|hurt') { continue }
    $order = 0; $letter = 0; $version = 0
    if ($extra -match '_order_(\d+)') { $order = [int]$Matches[1] }
    if ($extra -match '^_([a-z])(\s|_|$)') { $letter = [int][char]$Matches[1].ToLower() }
    if ($extra -match 'v(\d+)\.(\d+)') { $version = [int]$Matches[1] * 1000 + [int]$Matches[2] }
    [pscustomobject]@{
        File = $file; Clip = $clip; Extra = $extra
        Order = $order; Letter = $letter; Version = $version
        Key = ($file.DirectoryName + '|' + $clip).ToLower()
    }
}

$count = 0
foreach ($group in $found | Group-Object Key) {
    # Nothing to do if the mod already has the plain name.
    if ($group.Group | Where-Object { $_.Extra -eq '' }) { continue }
    $best = $group.Group | Sort-Object Order, Letter, @{ Expression = 'Version'; Descending = $true } | Select-Object -First 1
    $folder = Join-Path $Output $best.File.DirectoryName.Substring($Source.Length + 1)
    $null = New-Item -ItemType Directory -Force -Path $folder
    Copy-Item -LiteralPath $best.File.FullName -Destination (Join-Path $folder ($best.Clip + '.kf')) -Force
    $count++
}
Write-Host "$count animations copied to $Output"
