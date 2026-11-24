# dev/uia.ps1 — read-only UI Automation dump of the DSH window (labels + geometry).
#
#   powershell -ExecutionPolicy Bypass -File dev/uia.ps1               # tree, depth 6
#   powershell -ExecutionPolicy Bypass -File dev/uia.ps1 -Depth 3
#   powershell -ExecutionPolicy Bypass -File dev/uia.ps1 -Click "插件"  # left-click a label
#   powershell -ExecutionPolicy Bypass -File dev/uia.ps1 -Hover "插件"
#   powershell -ExecutionPolicy Bypass -File dev/uia.ps1 -Keys "^+r"    # hard refresh (needs focus)
param(
  [int]$Depth = 6,
  [string]$Click = '',
  [string]$Hover = '',
  [string]$Keys = '',
  [string]$TitleLike = 'DeepSeek Harness',
  [int]$MaxRows = 400
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WinUia {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, int dx, int dy, uint d, IntPtr e);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
}
"@

$proc = Get-Process | Where-Object {
  $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -like "*$TitleLike*"
} | Sort-Object StartTime | Select-Object -Last 1
if (-not $proc) { throw "no window containing '$TitleLike'" }
$hwnd = $proc.MainWindowHandle
if ([WinUia]::IsIconic($hwnd)) { [void][WinUia]::ShowWindow($hwnd, 9); Start-Sleep -Milliseconds 400 }

$root = [System.Windows.Automation.AutomationElement]::FromHandle($hwnd)
$walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker

$found = @()
function Walk($el, $level) {
  if ($level -gt $Depth -or $script:rows -ge $MaxRows) { return }
  $name = ''
  $type = ''
  $rect = $null
  try { $name = $el.Current.Name } catch { }
  try { $type = $el.Current.ControlType.ProgrammaticName -replace 'ControlType\.', '' } catch { }
  try { $rect = $el.Current.BoundingRectangle } catch { }
  if ($name -or $type -in @('Button', 'Edit', 'TreeItem', 'ListItem', 'MenuItem', 'Tab', 'TabItem', 'Hyperlink')) {
    $script:rows += 1
    $box = if ($rect -and $rect.Width -gt 0) { '{0:0},{1:0} {2:0}x{3:0}' -f $rect.X, $rect.Y, $rect.Width, $rect.Height } else { '-' }
    '{0}{1,-14} {2,-12} {3}' -f ('  ' * $level), $type, $box, $name
    if ($name) { $script:found += [pscustomobject]@{ Name = $name; Type = $type; Rect = $rect; Element = $el } }
  }
  $child = $walker.GetFirstChild($el)
  while ($child) {
    Walk $child ($level + 1)
    $child = $walker.GetNextSibling($child)
  }
}
$script:rows = 0
$script:found = @()

if (-not $Click -and -not $Hover -and -not $Keys) {
  Walk $root 0
  return
}

if ($Keys) {
  if ([WinUia]::GetForegroundWindow() -ne $hwnd) {
    [void][WinUia]::SetForegroundWindow($hwnd)
    Start-Sleep -Milliseconds 300
  }
  Add-Type -AssemblyName System.Windows.Forms
  [System.Windows.Forms.SendKeys]::SendWait($Keys)
  Write-Host "sent keys: $Keys"
  return
}

# click / hover: walk the tree, click the first element whose name contains the text
function FindEl($el, $needle) {
  $name = ''
  try { $name = $el.Current.Name } catch { }
  if ($name -and $name.Contains($needle)) {
    try {
      $r = $el.Current.BoundingRectangle
      if ($r.Width -gt 0 -and $r.Height -gt 0) { return $el }
    } catch { }
  }
  $c = $walker.GetFirstChild($el)
  while ($c) {
    $hit = FindEl $c $needle
    if ($hit) { return $hit }
    $c = $walker.GetNextSibling($c)
  }
  return $null
}

$target = FindEl $root $Click$Hover
if (-not $target) { throw "no element containing '$Click$Hover'" }
$r = $target.Current.BoundingRectangle
$x = [int]($r.X + $r.Width / 2)
$y = [int]($r.Y + $r.Height / 2)
Write-Host ("target '{0}' at {1},{2}" -f $target.Current.Name, $x, $y)

if (-not ([WinUia]::GetForegroundWindow() -eq $hwnd)) {
  [void][WinUia]::SetForegroundWindow($hwnd)
  Start-Sleep -Milliseconds 250
}
[void][WinUia]::SetCursorPos($x, $y)
Start-Sleep -Milliseconds 150
if ($Click) {
  [WinUia]::mouse_event(0x0002, 0, 0, 0, [IntPtr]::Zero)   # left down
  Start-Sleep -Milliseconds 60
  [WinUia]::mouse_event(0x0004, 0, 0, 0, [IntPtr]::Zero)   # left up
  Write-Host "clicked"
} else {
  Write-Host "hovered"
}
