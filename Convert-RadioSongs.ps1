# Stops the stutter when a radio song starts in NVForever.
# Makes a mono Ogg copy of every MP3 in a radio mod. NVForever plays that copy instead.
# Needs ffmpeg: https://ffmpeg.org
#
#   .\Convert-RadioSongs.ps1 -Source "C:\...\mods\CONELRAD Radio" -Output "C:\...\mods\CONELRAD Radio Fix"
#
# The original files are not changed. Turn the new folder on as its own mod.
param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Output
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { throw 'ffmpeg was not found. Install it, then run this again.' }
$Source = (Resolve-Path -LiteralPath $Source).ProviderPath.TrimEnd('\', '/')
$songs = Join-Path $Source 'Sound/songs'
if (-not (Test-Path -LiteralPath $songs)) { throw "No Sound\songs folder in $Source" }

$count = 0
foreach ($song in Get-ChildItem -LiteralPath $songs -Recurse -File -Filter '*.mp3') {
    $folder = Join-Path $Output $song.DirectoryName.Substring($Source.Length + 1)
    $null = New-Item -ItemType Directory -Force -Path $folder
    $new = Join-Path $folder ($song.BaseName + '_mono.ogg')
    & ffmpeg -nostdin -v error -y -i $song.FullName -vn -ac 1 -c:a libvorbis -q:a 4 $new
    if ($LASTEXITCODE -ne 0) { throw "ffmpeg could not convert $($song.Name)" }
    $count++
}
Write-Host "$count songs converted to $Output"
