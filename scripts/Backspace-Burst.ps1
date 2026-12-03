param([double]$Seconds = 1.2)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class BatonKey {
  [DllImport("user32.dll")]
  public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);
  public const byte VK_BACK = 0x08;
  public const uint KEYUP = 0x0002;
}
"@
[BatonKey]::keybd_event([BatonKey]::VK_BACK, 0, 0, [UIntPtr]::Zero)
Start-Sleep -Seconds $Seconds
[BatonKey]::keybd_event([BatonKey]::VK_BACK, 0, [BatonKey]::KEYUP, [UIntPtr]::Zero)