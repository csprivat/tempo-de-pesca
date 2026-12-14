param(
    [string]$GodotPath = $(if ($env:GODOT4) { $env:GODOT4 } else { "godot" }),
    [ValidatePattern('^[a-zA-Z][a-zA-Z0-9_]*$')][string]$Label = 'baseline',
    [switch]$Headless
)
$ErrorActionPreference = 'Stop'
$GodotPath = (Get-Command $GodotPath -CommandType Application -ErrorAction Stop).Source
$version = & $GodotPath --version
if ($version -notmatch '^4\.8\.') { throw "Godot 4.8 required, found $version" }
$projectDir = Split-Path $PSScriptRoot -Parent
$outputDir = Join-Path $projectDir '.validation/visual-reference'
$priorAppData = $env:APPDATA
$priorLocalAppData = $env:LOCALAPPDATA
try {
    foreach ($resolution in @(@(1920,1080), @(1280,720))) {
        $width, $height = $resolution
        $runDir = Join-Path $outputDir "$Label/${width}x${height}"
        $env:APPDATA = Join-Path $runDir 'profile'
        $env:LOCALAPPDATA = $env:APPDATA
        New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
        $arguments = @('--rendering-method','gl_compatibility','--audio-driver','Dummy','--path',('"' + $projectDir + '"'),'--windowed','--borderless','--resolution',"${width}x${height}",'--fixed-fps','60','res://tests/VisualReference.tscn','--quit-after','1200','--',"$width","$height",$Label)
        if ($Headless) { $arguments = @('--headless') + $arguments }
        $arguments -join ' ' | Set-Content (Join-Path $runDir 'command.txt')
        $process = Start-Process -FilePath $GodotPath -ArgumentList $arguments -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $runDir 'stdout.log') -RedirectStandardError (Join-Path $runDir 'stderr.log')
        $process.WaitForExit()
        $process.Refresh()
        $log = (Get-Content (Join-Path $runDir 'stdout.log') -Raw) + (Get-Content (Join-Path $runDir 'stderr.log') -Raw)
        # Preserve the known teardown warning in full logs; it is not a capture failure.
        $functionalLog = $log -replace 'ERROR: 2 resources still in use at exit[^\r\n]*', ''
        if ($process.ExitCode -ne 0 -or $log -notmatch 'VISUAL_REFERENCE_OK' -or $functionalLog -match 'SCRIPT ERROR|ERROR:|VISUAL_REFERENCE_FAILED') { throw "Visual reference failed: $runDir`n$log" }
        if ($log -match 'leaked at exit|resources still in use') { Write-Warning "Known resource cleanup warning; inspect $runDir/stderr.log" }
        if (-not $Headless) {
            foreach ($name in @('dique','itacimirim','pituacu','loja_varas')) {
                if (-not (Test-Path (Join-Path $runDir "$name.png"))) { throw "Missing capture: $name" }
            }
        }
        Write-Output "VISUAL_REFERENCE_RUN_OK $Label ${width}x${height} exit=$($process.ExitCode)"
    }
} finally {
    $env:APPDATA = $priorAppData
    $env:LOCALAPPDATA = $priorLocalAppData
}
