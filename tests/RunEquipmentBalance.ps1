param([string]$GodotPath = 'D:/Tempo de Pesca/Godot_v4.7.1-stable_win64.exe/Godot_v4.7.1-stable_win64_console.exe')
$ErrorActionPreference = 'Stop'
$projectDir = Split-Path $PSScriptRoot -Parent
$validationDir = Join-Path $projectDir '.validation/equipment-balance'
$priorAppData = $env:APPDATA
$priorLocalAppData = $env:LOCALAPPDATA
try {
    New-Item -ItemType Directory -Force -Path $validationDir | Out-Null
    $probes = @{
        'EconomyProbe' = 'ECONOMY_OK'
        'RodProgressionProbe' = 'RODS_OK'
        'FightBalanceProbe' = 'FIGHT_BALANCE_OK'
    }
    foreach ($probe in $probes.Keys) {
        $env:APPDATA = Join-Path $validationDir ($probe + '-profile')
        $env:LOCALAPPDATA = $env:APPDATA
        $scenePath = 'res://tests/' + $probe + '.tscn'
        $output = & $GodotPath --headless --path $projectDir $scenePath --quit-after 2400 2>&1
        $code = $LASTEXITCODE
        $output | Set-Content (Join-Path $validationDir ($probe + '.log'))
        $output | Write-Output
        $combined = $output -join [Environment]::NewLine
        if ($code -ne 0 -or $combined -notmatch $probes[$probe] -or $combined -match 'SCRIPT ERROR|ERROR:|_FAILED|Assertion failed') {
            throw "Equipment/balance validation failed: $probe"
        }
    }
    & (Join-Path $PSScriptRoot 'RunAct3.ps1') -GodotPath $GodotPath
    Write-Output 'EQUIPMENT_BALANCE_SUITE_OK'
} finally {
    $env:APPDATA = $priorAppData
    $env:LOCALAPPDATA = $priorLocalAppData
}
