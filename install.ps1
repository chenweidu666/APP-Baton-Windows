# Baton Windows 初装：DeepSeek 配置、脚本、G83 键位路径
param(
    [switch]$SkipConfig,
    [string]$ApiKey = "",
    [string]$Workspace = ""
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot
$ConfigDir = Join-Path $env:USERPROFILE ".config\baton-win"
$BatonBin = Join-Path $env:LOCALAPPDATA "Baton\bin"
$StateDir = Join-Path $env:LOCALAPPDATA "Baton\state"
$ScriptsSrc = Join-Path $Root "scripts"

if (-not $Workspace) {
    $Workspace = Join-Path $env:USERPROFILE "OneDrive\Furalike-Workspace\Github"
}
if (-not (Test-Path $Workspace)) {
    $Workspace = $env:USERPROFILE
}

New-Item -ItemType Directory -Force -Path $ConfigDir, $BatonBin, $StateDir | Out-Null

function New-CmdShim {
    param([string]$Name, [string]$Ps1Name)
    $ps1 = Join-Path $BatonBin $Ps1Name
    $cmd = Join-Path $BatonBin $Name
    @"
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "$ps1" %*
"@ | Set-Content -Path $cmd -Encoding ASCII
}

Write-Host "== 1/4 部署 cloud-asr 配置到 $ConfigDir =="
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
        Write-Host "   已写入 api_key（仅在本机，不进 git）"
    }
}

Write-Host "== 2/4 脚本到 $BatonBin =="
$toCopy = @(
    "Open-Workspace-Cursor.ps1",
    "Open-Workspace-OpenCode.ps1",
    "Backspace-Burst.ps1",
    "Window-Switcher.ps1",
    "Invoke-BatonPython.ps1"
)
foreach ($f in $toCopy) {
    Copy-Item (Join-Path $ScriptsSrc $f) (Join-Path $BatonBin $f) -Force
}
New-CmdShim "open-workspace-cursor.cmd" "Open-Workspace-Cursor.ps1"
New-CmdShim "open-workspace-opencode.cmd" "Open-Workspace-OpenCode.ps1"
New-CmdShim "backspace-burst.cmd" "Backspace-Burst.ps1"
New-CmdShim "window-switcher.cmd" "Window-Switcher.ps1"
Copy-Item (Join-Path $ScriptsSrc "cloud-asr-health.py") $BatonBin -Force
Write-Host "   已安装 .cmd 垫片（供未来 mapping argv 调用）"

Write-Host "== 3/4 键位 mapping.json（G83 路径）=="
$MapDest = Join-Path $ConfigDir "mapping.json"
$MapSrc = Join-Path $Root "system\mapping.json"
$mapText = Get-Content $MapSrc -Raw -Encoding UTF8
$replacements = @{
    "/home/chenwei/.local/bin/open-workspace-cursor" = ((Join-Path $BatonBin "open-workspace-cursor.cmd") -replace '\\', '/')
    "/home/chenwei/.local/bin/open-workspace-opencode" = ((Join-Path $BatonBin "open-workspace-opencode.cmd") -replace '\\', '/')
    "/home/chenwei/.local/bin/window-switcher" = ((Join-Path $BatonBin "window-switcher.cmd") -replace '\\', '/')
    "/home/chenwei/.local/bin/backspace-burst" = ((Join-Path $BatonBin "backspace-burst.cmd") -replace '\\', '/')
    "/home/chenwei/Workspace" = ($Workspace -replace '\\', '/')
}
foreach ($k in $replacements.Keys) {
    $mapText = $mapText.Replace($k, $replacements[$k])
}
$mapText | Set-Content $MapDest -Encoding UTF8
Write-Host "   $MapDest"

Write-Host "== 4/4 自检 DeepSeek =="
$healthPy = Join-Path $ScriptsSrc "cloud-asr-health.py"
$invokePy = Join-Path $ScriptsSrc "Invoke-BatonPython.ps1"
$env:BATON_ASR_CONFIG = $DestConfig
& powershell -NoProfile -ExecutionPolicy Bypass -File $invokePy $healthPy
if ($LASTEXITCODE -ne 0) {
    Write-Warning "cloud-asr-health 未通过，请检查 api_key 或网络"
}

Write-Host @"

✅ 初装完成。
   工作区默认: $Workspace
   语音配置:   $DestConfig
   键位配置:   $MapDest
   命令垫片:   $BatonBin

遥控 BLE 引擎仍在开发；当前可用：DeepSeek 语音链路与 Cursor/OpenCode 启动脚本。

"@