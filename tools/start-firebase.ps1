$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\setup-env.ps1"
Set-Location (Split-Path $PSScriptRoot -Parent)
$cli = Join-Path $env:NODE_PATH 'firebase-tools\lib\bin\firebase.js'
if (!(Test-Path -LiteralPath $cli)) {
    throw 'Firebase tools are missing. See README.md for installation steps.'
}
$arguments = @($cli, 'emulators:start', '--project', 'demo-wanderly', '--only', 'auth,firestore,database', '--export-on-exit=./emulator-data')
if (Test-Path -LiteralPath '.\emulator-data\firebase-export-metadata.json') { $arguments += '--import=./emulator-data' }
& node @arguments
