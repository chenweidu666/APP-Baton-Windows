# 在本机解析可用的 Python（避免 Windows Store 占位符 python.exe）
param(
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$PythonArgs
)
$Py = $env:BATON_PYTHON
if (-not $Py) {
    $Harness = Join-Path $env:LOCALAPPDATA "Programs\DeepSeek Harness\resources\runtime\primary-runtime\dependencies\python\python.exe"
    if (Test-Path $Harness) {
        $Py = $Harness
    }
}
if (-not $Py) {
    $cmd = Get-Command python -ErrorAction SilentlyContinue
    if ($cmd -and $cmd.Source -notmatch 'WindowsApps') {
        $Py = $cmd.Source
    }
}
if (-not $Py) {
    foreach ($c in @('py', 'python3')) {
        $cmd = Get-Command $c -ErrorAction SilentlyContinue
        if ($cmd) {
            $Py = $cmd.Source
            break
        }
    }
}
if (-not $Py) {
    throw "找不到 Python。请安装 Python 3.10+，或设置 BATON_PYTHON 指向解释器（本机可用 DeepSeek Harness 捆绑运行时）。"
}
& $Py @PythonArgs
exit $LASTEXITCODE