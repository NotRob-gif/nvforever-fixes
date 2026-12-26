#Requires -Version 7.0
# NVForever 0.9.2, NVFSAVE version 1 only. Write a separate copy of a manual save.
# Keep the original metadata, preview and JSON bytes except for engine.distance.
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Source,
    [Parameter(Mandatory)][string]$Output,
    [Parameter(Mandatory)][ValidateRange(60,450)][decimal]$Distance
)
$ErrorActionPreference = 'Stop'
$inputFile = Get-Item -LiteralPath $Source -Force
$target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Output)
if ($inputFile.Extension -ne '.nvfsave' -or [IO.Path]::GetExtension($target) -ne '.nvfsave') {
    throw 'Use .nvfsave files for both paths.'
}
if (Test-Path -LiteralPath $target) { throw 'Choose a new filename. Existing saves are never replaced.' }
if ($inputFile.Length -gt 128MB -or $inputFile.Length -lt 26) { throw 'Unexpected save size.' }
$bytes = [IO.File]::ReadAllBytes($inputFile.FullName)
if (-not [BitConverter]::IsLittleEndian -or
    [Text.Encoding]::ASCII.GetString($bytes, 0, 8) -cne ('NVFSAVE' + [char]0) -or
    [BitConverter]::ToUInt32($bytes, 8) -ne 1) { throw 'Expected a version 1 NVFSAVE file.' }

# A header, thumbnail and state follow the version. Each has a four-byte length.
function Read-BlockLength([long]$At) {
    if ($At + 4 -gt $bytes.LongLength) { throw 'Truncated block length.' }
    $length = [long][BitConverter]::ToUInt32($bytes, [int]$At)
    if ($At + 4 + $length -gt $bytes.LongLength) { throw 'Truncated block.' }
    return $length
}
$previewAt = 16 + (Read-BlockLength 12)
$stateAt = $previewAt + 4 + (Read-BlockLength $previewAt)
$size = Read-BlockLength $stateAt
if ($stateAt + 4 + $size -ne $bytes.LongLength) { throw 'Unexpected trailing data.' }
$utf8 = [Text.UTF8Encoding]::new($false, $true)
$state = $utf8.GetString($bytes, [int]($stateAt + 4), [int]$size)
$json = [Text.Json.JsonDocument]::Parse($state, [Text.Json.JsonDocumentOptions]::new())
try {
    $camera = $json.RootElement.GetProperty('engine').GetProperty('distance')
    $old = $camera.GetRawText()
    if ($camera.ValueKind -ne [Text.Json.JsonValueKind]::Number -or
        $camera.GetDouble() -lt 60 -or $camera.GetDouble() -gt 450) { throw 'Unexpected camera value.' }
}
finally { $json.Dispose() }

# Require one unambiguous numeric token. Round-tripping the whole save through
# ConvertTo-Json could change unrelated game data or round other numbers.
$tokens = [regex]::Matches($state, '"distance"\s*:\s*(?<value>[-+0-9.eE]+)')
if ($tokens.Count -ne 1 -or $tokens[0].Groups['value'].Value -cne $old) {
    throw 'Missing or ambiguous distance field.'
}
$token = $tokens[0].Groups['value']
$new = $Distance.ToString('0.0####', [Globalization.CultureInfo]::InvariantCulture)
$updated = $state.Remove($token.Index, $token.Length).Insert($token.Index, $new)
$check = [Text.Json.JsonDocument]::Parse($updated, [Text.Json.JsonDocumentOptions]::new())
try {
    if ($check.RootElement.GetProperty('engine').GetProperty('distance').GetRawText() -cne $new) {
        throw 'Camera validation failed.'
    }
}
finally { $check.Dispose() }

if ($PSCmdlet.ShouldProcess($target, "Create a camera save with distance $new")) {
    $payload = $utf8.GetBytes($updated)
    $stream = [IO.File]::Open($target, 'CreateNew', 'Write', 'None')
    try {
        $stream.Write($bytes, 0, [int]$stateAt)
        $stream.Write([BitConverter]::GetBytes([int]$payload.Length), 0, 4)
        $stream.Write($payload, 0, $payload.Length)
    }
    finally { $stream.Dispose() }
    Write-Output "Camera distance $old to $new. Created $target"
}
