param([string]$Device = 'emulator-5554')
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\setup-env.ps1"
Set-Location (Split-Path $PSScriptRoot -Parent)
$adb = "$env:ANDROID_HOME\platform-tools\adb.exe"
$devices = (& $adb devices) -join "`n"
if ($devices -notmatch "$Device\s+device") {
    if ($devices -notmatch [regex]::Escape($Device)) {
    Start-Process -FilePath "$env:ANDROID_HOME\emulator\emulator.exe" -ArgumentList '-avd','Pixel_7_API_36','-no-snapshot-load','-gpu','swiftshader','-no-audio' -WindowStyle Hidden
    }
    & $adb -s $Device wait-for-device
    $booted = $false
    for ($i=0; $i -lt 90; $i++) {
        if ((& $adb -s $Device shell getprop sys.boot_completed) -match '1') { $booted = $true; break }
        Start-Sleep -Seconds 2
    }
    if (!$booted) { throw 'Android has not finished booting. Wait, then run this script again.' }
}
try { Invoke-RestMethod 'http://127.0.0.1:4400/emulators' -TimeoutSec 3 | Out-Null }
catch { throw 'Start tools\start-firebase.ps1 in a separate PowerShell window first.' }
& flutter config --no-enable-linux-desktop --no-enable-windows-desktop | Out-Null
& flutter pub get --offline
if ($LASTEXITCODE -ne 0) { throw 'Dependency setup failed. Run flutter pub get with internet access.' }
& flutter run -d $Device
