param(
    [string]$Target = $env:BATON_WORKSPACE
)
if (-not $Target) {
    $Target = Join-Path $env:USERPROFILE "OneDrive\Furalike-Workspace\Github"
}
if (-not (Test-Path $Target)) {
    $Target = $env:USERPROFILE
}
$cursorCmd = Get-Command cursor -ErrorAction SilentlyContinue
$exe = if ($cursorCmd) { $cursorCmd.Source } else { $null }
if (-not $exe) {
    $exe = Join-Path $env:LOCALAPPDATA "Programs\cursor\Cursor.exe"
}
if (-not (Test-Path $exe)) {
    throw "找不到 Cursor：$exe"
}
Start-Process -FilePath $exe -ArgumentList "`"$Target`""