param(
    [string]$Target = $env:BATON_WORKSPACE
)
if (-not $Target) {
    $Target = Join-Path $env:USERPROFILE "OneDrive\Furalike-Workspace\Github"
}
if (-not (Test-Path $Target)) { $Target = $env:USERPROFILE }
$oc = Get-Command opencode -ErrorAction SilentlyContinue
if ($oc) {
    Start-Process -FilePath $oc.Source -ArgumentList "`"$Target`"" -WorkingDirectory $Target
    exit 0
}
$wt = Get-Command wt -ErrorAction SilentlyContinue
if ($wt) {
    Start-Process wt -ArgumentList "-d", $Target, "powershell", "-NoExit", "-Command", "opencode"
    exit 0
}
Write-Warning "未找到 opencode / wt；请安装 OpenCode CLI 后重试。目录: $Target"