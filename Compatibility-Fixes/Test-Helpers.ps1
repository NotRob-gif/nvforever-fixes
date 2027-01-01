#Requires -Version 7.0
# Standalone tests using synthetic inputs only. No game files, modules or elevation required.
$ErrorActionPreference = 'Stop'
$camera = Join-Path $PSScriptRoot 'New-CameraSave.ps1'
$models = Join-Path $PSScriptRoot 'Copy-MakarovModels.ps1'
$script:passed = 0
function Confirm-Case([bool]$Ok, [string]$Name) {
    if (-not $Ok) { throw "FAIL $Name" }
    $script:passed++
    Write-Host "PASS $Name"
}
function Confirm-Rejection([scriptblock]$Action, [string]$Expected) {
    try { & $Action }
    catch {
        if ($_.Exception.Message -notmatch $Expected) { throw }
        return
    }
    throw "Expected a rejection matching $Expected"
}
function Write-Fixture([string]$Path, [string]$Body, [int]$Version = 1) {
    $writer = [IO.BinaryWriter]::new([IO.File]::Create($Path))
    try {
        $writer.Write([Text.Encoding]::ASCII.GetBytes('NVFSAVE' + [char]0))
        $writer.Write($Version)
        foreach ($part in @('{}','dummy preview',$Body)) {
            $block = [Text.Encoding]::UTF8.GetBytes($part)
            $writer.Write([int]$block.Length)
            $writer.Write($block)
        }
    }
    finally { $writer.Dispose() }
}
$root = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$leaf = 'nvf-test-' + [guid]::NewGuid().ToString('N')
$work = [IO.Directory]::CreateDirectory([IO.Path]::Combine($root, $leaf)).FullName
try {
    $inputPath = Join-Path $work 'sample.nvfsave'
    $result = Join-Path $work 'copy.nvfsave'
    $expected = Join-Path $work 'expected.nvfsave'
    $other = Join-Path $work 'other.nvfsave'
    $sample = '{"name":"Café","engine":{"distance":170.0},"other":0.10000001}'
    Write-Fixture $inputPath $sample
    $original = (Get-FileHash -LiteralPath $inputPath).Hash
    Write-Fixture $expected ($sample.Replace('170.0','438.79993'))
    & $camera -Source $inputPath -Output $result -Distance 438.79993 -WhatIf
    Confirm-Case (-not (Test-Path -LiteralPath $result)) 'Camera preview writes nothing'
    $null = & $camera -Source $inputPath -Output $result -Distance 438.79993
    $hash = (Get-FileHash -LiteralPath $result).Hash
    Confirm-Case ($hash -eq (Get-FileHash -LiteralPath $expected).Hash) 'Length, zoom and all unrelated bytes'
    Confirm-Case ($original -eq (Get-FileHash -LiteralPath $inputPath).Hash) 'Source preserved'
    Confirm-Rejection { & $camera $inputPath $result 123 } 'Existing saves'
    Confirm-Case ($hash -eq (Get-FileHash -LiteralPath $result).Hash) 'Existing copy preserved'
    Confirm-Rejection { & $camera $inputPath $other 451 } 'Distance'
    Confirm-Case (-not (Test-Path -LiteralPath $other)) 'Out-of-range zoom'
    Write-Fixture $inputPath $sample 2
    Confirm-Rejection { & $camera $inputPath $other 100 } 'version 1'
    Confirm-Case (-not (Test-Path -LiteralPath $other)) 'Unknown save version'
    Write-Fixture $inputPath '{"engine":{"distance":170},"other":{"distance":200}}'
    Confirm-Rejection { & $camera $inputPath $other 100 } 'ambiguous'
    Confirm-Case (-not (Test-Path -LiteralPath $other)) 'Ambiguous field'
    Write-Fixture $inputPath $sample
    $data = [IO.File]::ReadAllBytes($inputPath)
    [IO.File]::WriteAllBytes($inputPath, $data[0..($data.Length - 3)])
    Confirm-Rejection { & $camera $inputPath $other 100 } 'Truncated'
    Confirm-Case (-not (Test-Path -LiteralPath $other)) 'Truncated data'

    $src = Join-Path $work 'source [test]'
    $folder = [IO.Directory]::CreateDirectory((Join-Path $src 'meshes/weapons/AnotherMil/Makarov')).FullName
    $out = Join-Path $work 'model output'
    $names = 'CP','CPExt','CPExtSil','CPSil','Ext','ExtSil','Sil'
    foreach ($suffix in $names[0..5]) {
        [IO.File]::WriteAllText((Join-Path $folder "Makarov$suffix.nif"), $suffix)
    }
    Confirm-Rejection { & $models $src $out } 'MakarovSil.nif'
    Confirm-Case (-not (Test-Path -LiteralPath $out)) 'Missing input leaves no partial model folder'
    [IO.File]::WriteAllText((Join-Path $folder 'MakarovSil.nif'), 'Sil')
    [IO.File]::WriteAllText((Join-Path $folder 'Makarov.nif'), 'unrelated')
    & $models $src $out -WhatIf
    Confirm-Case (-not (Test-Path -LiteralPath $out)) 'Model preview writes nothing'
    Confirm-Rejection { & $models $src (Join-Path $src 'nested') } 'outside the source'
    Confirm-Case (-not (Test-Path -LiteralPath (Join-Path $src 'nested'))) 'No output inside source'
    $null = & $models $src $out
    $copies = @(Get-ChildItem -LiteralPath $out -File -Recurse)
    Confirm-Case ($copies.Count -eq 7) 'Only the seven intended models'
    Confirm-Rejection { & $models $src $out } 'new output directory'
    foreach ($suffix in $names) {
        $path = Join-Path $out "meshes/weapons/MMP/Makarov/Makarov$suffix.nif"
        if ([IO.File]::ReadAllText($path) -cne $suffix) { throw "Wrong model for $suffix" }
    }
    Confirm-Case $true 'Correct paths and content preserved on a repeat run'
}
finally {
    $actual = (Resolve-Path -LiteralPath $work).Path
    if ($actual -eq [IO.Path]::Combine($root, $leaf) -and $leaf -match '^nvf-test-[0-9a-f]{32}$') {
        Remove-Item -LiteralPath $actual -Recurse -Force
    }
}
Write-Host "$script:passed checks passed"
