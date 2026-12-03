# DeepSeek 语音配置自检（不打印 Key）
$ErrorActionPreference = "Stop"
$Root = Split-Path $PSScriptRoot -Parent
Set-Location $Root
$invoke = Join-Path $PSScriptRoot "Invoke-BatonPython.ps1"
$health = Join-Path $PSScriptRoot "cloud-asr-health.py"
powershell -NoProfile -ExecutionPolicy Bypass -File $invoke $health @args
exit $LASTEXITCODE