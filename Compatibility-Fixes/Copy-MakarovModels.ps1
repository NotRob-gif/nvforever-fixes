#Requires -Version 7.0
# Recreate the seven Makarov model aliases from a local copy of Another Millenia.
# Source is the mod root containing meshes. Output must be a new mod directory.
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Source,
    [Parameter(Mandatory)][string]$Output
)
$ErrorActionPreference = 'Stop'
$sourceDir = (Get-Item -LiteralPath $Source -Force).FullName
$outDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Output)
if (Test-Path -LiteralPath $outDir) { throw 'Choose a new output directory.' }
$prefix = $sourceDir.TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
if ($outDir.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Choose a separate output directory outside the source mod.'
}
$from = Join-Path $sourceDir 'meshes/weapons/AnotherMil/Makarov'
$to = Join-Path $outDir 'meshes/weapons/MMP/Makarov'
$names = 'MakarovCP.nif', 'MakarovCPExt.nif', 'MakarovCPExtSil.nif', 'MakarovCPSil.nif',
         'MakarovExt.nif', 'MakarovExtSil.nif', 'MakarovSil.nif'

# Validate all inputs before creating any files. Never replace an existing mesh.
$sources = foreach ($name in $names) {
    $item = Get-Item -LiteralPath (Join-Path $from $name) -Force
    if ($item.PSIsContainer -or $item.Length -eq 0 -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw "Expected a nonempty local file for $name."
    }
    $item
}
if ($PSCmdlet.ShouldProcess($to, 'Create seven Makarov model aliases')) {
    [void][IO.Directory]::CreateDirectory($to)
    foreach ($item in $sources) {
        $target = Join-Path $to $item.Name
        [IO.File]::Copy($item.FullName, $target, $false)
        if ((Get-FileHash -LiteralPath $item.FullName -Algorithm SHA256).Hash -ne
            (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash) {
            throw "Verification failed for $($item.Name). Leave this output disabled."
        }
    }
    Write-Output "Verified seven models in $outDir"
}
