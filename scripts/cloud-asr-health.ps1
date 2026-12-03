# DeepSeek 语音配置自检（不打印 Key）
$ErrorActionPreference = "Stop"
$Root = Split-Path $PSScriptRoot -Parent
Set-Location $Root
python (Join-Path $PSScriptRoot "cloud-asr-health.py") @args
exit $LASTEXITCODE