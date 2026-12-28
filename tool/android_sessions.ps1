# Requires a dedicated AOSP emulator with the debug APK installed.
param([Parameter(Mandatory)][ValidatePattern('^emulator-[0-9]+$')][string]$Serial)
$ErrorActionPreference = 'Stop'
$app = 'com.dimsseung.logiq'

function Invoke-LogiqShell([string]$Command) {
    $result = adb -s $Serial shell $Command
    if ($LASTEXITCODE -ne 0) { throw "ADB failed: $Command" }
    return $result
}

function Get-LogiqProfile {
    $snapshot = Invoke-LogiqShell "run-as $app sqlite3 -readonly databases/logiq.db 'select snapshot from player'"
    if ($snapshot) { return ($snapshot | ConvertFrom-Json) }
}

function Find-LogiqControl([string]$Label) {
    for ($attempt = 0; $attempt -lt 4; $attempt++) {
        Start-Sleep -Milliseconds 650
        $null = Invoke-LogiqShell 'uiautomator dump /sdcard/logiq.xml'
        [xml]$screen = Invoke-LogiqShell 'cat /sdcard/logiq.xml'
        foreach ($node in $screen.SelectNodes('//node')) {
            if ($node.'content-desc' -like "*$Label*" -and $node.clickable -eq 'true') {
                return $node
            }
        }
    }
    throw "Missing control: $Label"
}

function Select-LogiqControl([string]$Label) {
    $node = Find-LogiqControl $Label
    $bounds = [regex]::Matches($node.bounds, '[0-9]+')
    $x = [int]( ([int]$bounds[0].Value + [int]$bounds[2].Value) / 2 )
    $y = [int]( ([int]$bounds[1].Value + [int]$bounds[3].Value) / 2 )
    Invoke-LogiqShell "input tap $x $y"
}

function Restart-LogiqTask {
    Invoke-LogiqShell "am start -W -f 0x10008000 -n $app/.MainActivity"
    $null = Find-LogiqControl 'Beranda'
}

Restart-LogiqTask
$initial = Get-LogiqProfile
if ($initial.active.math -or $initial.legacy.math -or $initial.version -eq 1) {
    throw 'Use an emulator without an existing Math Quiz or legacy save.'
}
Select-LogiqControl 'Daftar'
Select-LogiqControl 'Math Quiz'
Select-LogiqControl 'Mudah'
$null = Find-LogiqControl 'Jeda'
Invoke-LogiqShell 'input keyevent BACK'
Select-LogiqControl 'Simpan & keluar'
$null = Find-LogiqControl 'Lanjutkan'
$saved = Get-LogiqProfile
if (-not $saved.active.math) { throw 'Missing SQLite save' }
Invoke-LogiqShell "am force-stop $app"
Restart-LogiqTask
Select-LogiqControl 'Lanjutkan'
$null = Find-LogiqControl 'Jeda'
$running = Get-LogiqProfile
if ($running.active.math) { throw 'Resume did not consume save' }
$before = Invoke-LogiqShell "pidof $app"
Restart-LogiqTask
$after = Invoke-LogiqShell "pidof $app"
$final = Get-LogiqProfile
if ($final.active.math) { throw 'Temporary round restored' }
$saved.active.PSObject.Properties.Remove('math')
foreach ($field in 'active','stats','xp','gold','badges','owned','wear','pins','name') {
    if (($saved.$field | ConvertTo-Json -Depth 20 -Compress) -ne ($final.$field | ConvertTo-Json -Depth 20 -Compress)) {
        throw "Unexpected change to $field"
    }
}
Write-Output "PASS: save, force-stop, resume, task recreation. PID $before -> $after"
