param([string]$GodotPath = 'D:/Tempo de Pesca/Godot_v4.7.1-stable_win64.exe/Godot_v4.7.1-stable_win64_console.exe')
$ErrorActionPreference = 'Stop'
$projectDir = Split-Path $PSScriptRoot -Parent
$validationDir = Join-Path $projectDir '.validation/act3'
$priorAppData = $env:APPDATA
$priorLocalAppData = $env:LOCALAPPDATA
try {
    $env:APPDATA = Join-Path $validationDir 'test-profile'
    $env:LOCALAPPDATA = $env:APPDATA
    New-Item -ItemType Directory -Force -Path $validationDir | Out-Null
    foreach ($mode in @('main', 'resume', 'finished')) {
        $modeArgs = @()
        if ($mode -ne 'main') { $modeArgs = @('--', ('--' + $mode)) }
        $output = & $GodotPath --headless --path $projectDir res://tests/Act3Integration.tscn --quit-after 3600 @modeArgs 2>&1
        $code = $LASTEXITCODE
        $output | Set-Content (Join-Path $validationDir ($mode + '.log'))
        $output | Write-Output
        if ($code -ne 0 -or ($output -join [Environment]::NewLine) -notmatch 'ACT3_INTEGRATION_OK' -or ($output -join [Environment]::NewLine) -match 'SCRIPT ERROR|ACT3_CHECK_FAILED|Assertion failed') {
            throw "ACT III integration failed: $mode"
        }
    }
} finally {
    $env:APPDATA = $priorAppData
    $env:LOCALAPPDATA = $priorLocalAppData
}

