<#
  dev/shot.ps1 — capture the running DSH window to PNG without stealing focus.

  Usage:
    pwsh -File dev/shot.ps1 -Out shots/baseline.png
    pwsh -File dev/shot.ps1 -Out shots/x.png -Crop 0,0,1296,828

  PrintWindow(.., 2) asks the app to render into our DC, so the window may sit in
  the background. Coordinates are physical pixels of the window rect.
#>
param(
  [Parameter(Mandatory = $true)][string]$Out,
  [string]$TitleLike = 'DeepSeek Harness',
  [int[]]$Crop = @()
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

if (-not ("WinShot" -as [type])) {
  Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WinShot {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint flags);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern int GetWindowTextLength(IntPtr h);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, System.Text.StringBuilder s, int n);
}
"@
}

. "$PSScriptRoot\_findwin.ps1" -TitleLike $TitleLike
$found = Get-DshWindow $TitleLike
if (-not $found) { throw "no visible window whose title contains '$TitleLike'" }
$hwnd = $found.Handle
Write-Host ("window: hwnd={0} title='{1}'" -f $hwnd, $found.Title)

if ([WinShot]::IsIconic($hwnd)) { [void][WinShot]::ShowWindow($hwnd, 9); Start-Sleep -Milliseconds 500 }

$r = New-Object WinShot+RECT
if (-not [WinShot]::GetWindowRect($hwnd, [ref]$r)) { throw "GetWindowRect failed" }
$w = $r.Right - $r.Left; $h = $r.Bottom - $r.Top
Write-Host ("rect: {0},{1} {2}x{3} (foreground={4})" -f $r.Left, $r.Top, $w, $h, ([WinShot]::GetForegroundWindow() -eq $hwnd))

$bmp = New-Object System.Drawing.Bitmap($w, $h)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$hdc = $g.GetHdc()
# 2 = PW_RENDERFULLCONTENT (works for Chromium surfaces)
if (-not [WinShot]::PrintWindow($hwnd, $hdc, 2)) {
  # Fallback: some composited windows refuse PrintWindow while occluded, so
  # read the same rect straight off the desktop instead of failing the shot.
  $g.ReleaseHdc($hdc)
  $g.Dispose(); $bmp.Dispose()
  Write-Host "PrintWindow failed; falling back to screen capture"
  $bmp = New-Object System.Drawing.Bitmap($w, $h)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($r.Left, $r.Top, 0, 0, (New-Object System.Drawing.Size($w, $h)))
  $g.Dispose()
} else {
  $g.ReleaseHdc($hdc)
  $g.Dispose()
}

if ($Crop.Count -eq 4) {
  $rect = New-Object System.Drawing.Rectangle($Crop[0], $Crop[1], $Crop[2], $Crop[3])
  $dst = $bmp.Clone($rect, $bmp.PixelFormat)
  $bmp.Dispose()
  $bmp = $dst
}

$dir = Split-Path -Parent $Out
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
$path = if ([System.IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path (Get-Location) $Out }
$bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Host ("saved: {0} ({1} bytes)" -f $path, (Get-Item $path).Length)
