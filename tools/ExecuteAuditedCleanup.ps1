$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Split-Path $PSScriptRoot -Parent)).TrimEnd('\')
$prefix = $root + '\'
if (Get-Process *godot* -ErrorAction SilentlyContinue) { throw 'Feche o Godot antes da limpeza.' }
$inventory = Import-Csv -LiteralPath (Join-Path $root 'docs/AUDITORIA_ASSETS_2026-10-31.csv') -Delimiter ';'
$supportFiles = @(Get-ChildItem -LiteralPath (Join-Path $root 'tests'), (Join-Path $root 'tools') -File -Recurse | Where-Object Extension -in '.gd','.tscn','.tres','.py','.ps1','.json')
$supportText = ($supportFiles | Where-Object FullName -ne $PSCommandPath | ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }) -join "`n"
$delete = [Collections.Generic.List[string]]::new()
$preserved = [Collections.Generic.List[object]]::new()
foreach ($row in $inventory) {
    if ($row.situacao -ne 'SEM_REFERENCIA_ENCONTRADA_REVISAR') { continue }
    $relative = $row.arquivo
    if ([IO.Path]::GetFileName($relative) -eq '.gdignore') { continue }
    $directory = $relative.Substring(0, $relative.LastIndexOf('/') + 1)
    $basename = [IO.Path]::GetFileName($relative)
    if ($supportText.Contains($basename) -or $supportText.Contains('res://' + $directory)) {
        $preserved.Add($row)
        continue
    }
    $delete.Add($relative)
    if (Test-Path -LiteralPath (Join-Path $root ($relative + '.import'))) { $delete.Add($relative + '.import') }
}
$directories = @('.godot','art_review','.validation')
# Validate every resolved target and forbid reparse points before any removal.
$manifest = [Collections.Generic.List[object]]::new()
foreach ($relative in @($delete.ToArray()) + $directories) {
    $absolute = [IO.Path]::GetFullPath((Join-Path $root $relative))
    if (-not $absolute.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) { throw "Fora do projeto: $absolute" }
    if (-not (Test-Path -LiteralPath $absolute)) { throw "Arquivo mudou desde a auditoria: $absolute" }
    $item = Get-Item -LiteralPath $absolute -Force
    $items = @($item)
    if ($item.PSIsContainer) { $items += @(Get-ChildItem -LiteralPath $absolute -Recurse -Force) }
    foreach ($entry in $items) {
        if ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Link encontrado: $($entry.FullName)" }
        if (-not $entry.PSIsContainer) {
            $manifest.Add([pscustomobject]@{arquivo=$entry.FullName.Substring($prefix.Length).Replace('\','/'); bytes=$entry.Length})
        }
    }
}
$manifest | Export-Csv -LiteralPath (Join-Path $root 'docs/REMOCAO_EXECUTADA_2026-10-31.csv') -Delimiter ';' -NoTypeInformation -Encoding utf8BOM
$preserved | Export-Csv -LiteralPath (Join-Path $root 'docs/ASSETS_PRESERVADOS_MANUTENCAO_2026-10-31.csv') -Delimiter ';' -NoTypeInformation -Encoding utf8BOM
foreach ($relative in $delete) { Remove-Item -LiteralPath (Join-Path $root $relative) -Force }
foreach ($relative in $directories) { Remove-Item -LiteralPath (Join-Path $root $relative) -Recurse -Force }
[pscustomobject]@{ArquivosRemovidos=$manifest.Count; BytesRemovidos=($manifest | Measure-Object bytes -Sum).Sum; AssetsPreservadosPorManutencao=$preserved.Count; ArquivosAssetsRemovidos=$delete.Count} | Format-List
