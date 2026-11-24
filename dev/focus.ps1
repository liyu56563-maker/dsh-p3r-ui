# dev/focus.ps1 — bring the DSH window to the foreground reliably.
#
#   powershell -ExecutionPolicy Bypass -File dev/focus.ps1
#   powershell -ExecutionPolicy Bypass -File dev/focus.ps1 -Keys "^+r"
#
# SetForegroundWindow is refused for processes that do not own the foreground,
# which is why SendKeys silently went nowhere; the thread-input attach below is
# the standard way around that restriction.
param(
  [string]$Keys = '',
  [string]$TitleLike = 'DeepSeek Harness'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WinFocus {
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern void SwitchToThisWindow(IntPtr h, bool alt);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, IntPtr pid);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint attach, uint to, bool on);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr SetActiveWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr SetFocus(IntPtr h);
}
"@

. "$PSScriptRoot\_findwin.ps1" -TitleLike $TitleLike
$found = Get-DshWindow $TitleLike
if (-not $found) { throw "no window containing '$TitleLike'" }
$hwnd = $found.Handle

if ([WinFocus]::IsIconic($hwnd)) { [void][WinFocus]::ShowWindow($hwnd, 9); Start-Sleep -Milliseconds 400 }

$attempt = 0
while ([WinFocus]::GetForegroundWindow() -ne $hwnd -and $attempt -lt 4) {
  $attempt += 1
  $fg = [WinFocus]::GetForegroundWindow()
  $fgThread = [WinFocus]::GetWindowThreadProcessId($fg, [IntPtr]::Zero)
  $me = [WinFocus]::GetCurrentThreadId()
  $attached = $false
  if ($fgThread -ne 0 -and $fgThread -ne $me) { $attached = [WinFocus]::AttachThreadInput($me, $fgThread, $true) }
  [void][WinFocus]::BringWindowToTop($hwnd)
  [void][WinFocus]::SetForegroundWindow($hwnd)
  [void][WinFocus]::SetActiveWindow($hwnd)
  if ($attached) { [void][WinFocus]::AttachThreadInput($me, $fgThread, $false) }
  if ([WinFocus]::GetForegroundWindow() -ne $hwnd) {
    [WinFocus]::SwitchToThisWindow($hwnd, $true)
  }
  Start-Sleep -Milliseconds 350
}

$ok = [WinFocus]::GetForegroundWindow() -eq $hwnd
Write-Host ("focus: hwnd={0} foreground={1} (attempts={2})" -f $hwnd, $ok, $attempt)
if (-not $ok) { throw 'could not bring the window to the foreground' }

if ($Keys) {
  Start-Sleep -Milliseconds 250
  [System.Windows.Forms.SendKeys]::SendWait($Keys)
  Write-Host "sent keys: $Keys"
}
