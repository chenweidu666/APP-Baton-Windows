# 简易窗口切换：循环 Alt+Tab（占位；完整版应对齐 Linux window-switcher）
param([int]$Count = 8)
Add-Type -AssemblyName System.Windows.Forms
for ($i = 0; $i -lt $Count; $i++) {
    [System.Windows.Forms.SendKeys]::SendWait("%{TAB}")
    Start-Sleep -Milliseconds 120
}