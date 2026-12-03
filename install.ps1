# Baton Windows 初装：配置目录、键位、DeepSeek 语音配置模板
param(
    [switch]$SkipConfig,
    [string]$ApiKey = ""
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$ConfigDir = Join-Path $env:USERPROFILE ".config\baton-win"
$LocalBin = Join-Path $env:USERPROFILE ".local\bin"
$StateDir = Join-Path $env:USERPROFILE ".local\state\baton-win"

New-Item -ItemType Directory -Force -Path $ConfigDir, $LocalBin, $StateDir | Out-Null

Write-Host "== 1/3 部署 cloud-asr 配置到 $ConfigDir =="
$DestConfig = Join-Path $ConfigDir "cloud-asr.json"
$Example = Join-Path $Root "system\cloud-asr.json.example"
if (-not $SkipConfig) {
    if (-not (Test-Path $DestConfig)) {
        Copy-Item $Example $DestConfig
        Write-Host "   已复制模板 → $DestConfig"
    }
    else {
        Write-Host "   保留已有 $DestConfig"
    }
    if ($ApiKey) {
        $json = Get-Content $DestConfig -Raw -Encoding UTF8 | ConvertFrom-Json
        $json.api_key = $ApiKey
        $json | ConvertTo-Json -Depth 8 | Set-Content $DestConfig -Encoding UTF8
        Write-Host "   已写入 api_key（仅在本机配置文件，不进 git）"
    }
}

Write-Host "== 2/3 键位 mapping.json =="
$MapDest = Join-Path $ConfigDir "mapping.json"
$MapSrc = Join-Path $Root "system\mapping.json"
if (Test-Path $MapSrc) {
    Copy-Item $MapSrc $MapDest -Force
    Write-Host "   $MapDest"
}

Write-Host "== 3/3 用户 PATH 提示 =="
Write-Host @"

后续步骤（本机 G83）：
  1. 配对小米蓝牙语音遥控器（设备管理器 / 设置 → 蓝牙）
  2. 在 PowerShell 中：
       cd "$Root"
       `$env:BATON_ASR_CONFIG = "$DestConfig"
       python scripts\cloud-asr-health.py
  3. 完整遥控引擎（BLE + 按键注入）开发中；语音模块已默认走 DeepSeek。

"@