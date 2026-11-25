. "$PSScriptRoot\setup-env.ps1"
& node "$PSScriptRoot\test-rules.cjs"
exit $LASTEXITCODE
