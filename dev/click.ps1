# dev/click.ps1 — click or hover a window-relative point in the DSH window.
#
#   powershell -ExecutionPolicy Bypass -File dev/click.ps1 -X 54 -Y 156
#   powershell -ExecutionPolicy Bypass -File dev/click.ps1 -X 640 -Y 400 -Hover
#   powershell -ExecutionPolicy Bypass -File dev/click.ps1 -X 640 -Y 400 -Right
#
# Coordinates are measured against the PNG produced by dev/shot.ps1, so the
# window's screen origin is added here.
param(
  [Parameter(Mandatory = $true)][int]$X,
  [Parameter(Mandatory = $true)][int]$Y,
  [switch]$Hover,
  [switch]$Right,
  [string]$TitleLike = 'DeepSeek Harness'
)

$ErrorActionPreference = 'Stop'

if (-not ("WinClick" -as [type])) {
  Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WinClick {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, int dx, int dy, uint d, IntPtr e);
}
"@
}

. "$PSScriptRoot\_findwin.ps1" -TitleLike $TitleLike
$found = Get-DshWindow $TitleLike
if (-not $found) { throw "no window containing '$TitleLike'" }
$hwnd = $found.Handle

if ([WinClick]::GetForegroundWindow() -ne $hwnd) {
  [void][WinClick]::SetForegroundWindow($hwnd)
  Start-Sleep -Milliseconds 300
}

$r = New-Object WinClick+RECT
[void][WinClick]::GetWindowRect($hwnd, [ref]$r)
$sx = $r.Left + $X
$sy = $r.Top + $Y
[void][WinClick]::SetCursorPos($sx, $sy)
Start-Sleep -Milliseconds 180

if ($Hover) {
  Write-Host "hovered $X,$Y (screen $sx,$sy)"
  return
}

if ($Right) {
  [WinClick]::mouse_event(0x0008, 0, 0, 0, [IntPtr]::Zero)
  Start-Sleep -Milliseconds 40
  [WinClick]::mouse_event(0x0010, 0, 0, 0, [IntPtr]::Zero)
} else {
  [WinClick]::mouse_event(0x0002, 0, 0, 0, [IntPtr]::Zero)
  Start-Sleep -Milliseconds 50
  [WinClick]::mouse_event(0x0004, 0, 0, 0, [IntPtr]::Zero)
}
Write-Host "clicked $X,$Y (screen $sx,$sy)"
