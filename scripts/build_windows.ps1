$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$BuildDate = Get-Date -Format "dd.MM.yyyy"
$BuildTime = Get-Date -Format "HH:mm"

flutter build windows --release `
  "--dart-define=BUILD_DATE=$BuildDate" `
  "--dart-define=BUILD_TIME=$BuildTime"
