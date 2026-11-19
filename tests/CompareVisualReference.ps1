param(
    [ValidatePattern('^[a-zA-Z][a-zA-Z0-9_]*$')][string]$Reference = 'baseline',
    [ValidatePattern('^[a-zA-Z][a-zA-Z0-9_]*$')][string]$Candidate = 'repeat'
)
$ErrorActionPreference = 'Stop'
$root = Join-Path (Split-Path $PSScriptRoot -Parent) '.validation/visual-reference'
$results = foreach ($resolution in @('1920x1080','1280x720')) {
    $before = Get-Content (Join-Path $root "$Reference/$resolution/manifest.json") -Raw | ConvertFrom-Json
    $after = Get-Content (Join-Path $root "$Candidate/$resolution/manifest.json") -Raw | ConvertFrom-Json
    foreach ($name in @('dique','itacimirim','pituacu','loja_varas')) {
        $left = $before.captures | Where-Object id -EQ $name
        $right = $after.captures | Where-Object id -EQ $name
        $framing = ($left | ConvertTo-Json -Depth 8 -Compress) -eq ($right | ConvertTo-Json -Depth 8 -Compress)
        $a = Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root "$Reference/$resolution/$name.png")
        $b = Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $root "$Candidate/$resolution/$name.png")
        [pscustomobject]@{Resolution=$resolution; Capture=$name; SameFraming=$framing; Identical=($a.Hash -eq $b.Hash); ReferenceSHA256=$a.Hash; CandidateSHA256=$b.Hash}
    }
}
$results | ConvertTo-Json | Set-Content (Join-Path $root "compare_${Reference}_${Candidate}.json")
$results | Format-Table Resolution,Capture,SameFraming,Identical
if ($results.Where({-not $_.SameFraming}).Count) { throw 'Camera, actors or PNG dimensions differ; invalid visual comparison.' }
# Changed pixels are expected after actual visual edits; always report them.
Write-Output "VISUAL_REFERENCE_COMPARISON_OK identical=$($results.Where({$_.Identical}).Count)/8"
