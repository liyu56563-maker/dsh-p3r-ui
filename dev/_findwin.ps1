# dev/_findwin.ps1 — dot-source helper: locate the DSH window handle.
#
# The Electron main window is not always reported through Process.MainWindowHandle
# (it can read empty for a while after the window is recreated), so the search
# walks UI Automation's top-level windows by title first and only falls back to
# the process list. Returns the handle via $script:DshHwnd / $script:DshTitle.
param([string]$TitleLike = 'DeepSeek Harness')

Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes

function Get-DshWindow([string]$like) {
  $root = [System.Windows.Automation.AutomationElement]::RootElement
  $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
  $child = $walker.GetFirstChild($root)
  $best = $null
  $bestArea = 0
  while ($child) {
    $name = ''
    try { $name = $child.Current.Name } catch { }
    $handle = [IntPtr]::Zero
    try { $handle = [IntPtr]$child.Current.NativeWindowHandle } catch { }
    if ($name -and $name -like "*$like*" -and $handle -ne [IntPtr]::Zero) {
      # A browser tab titled "DeepSeek Harness ..." also matches the title, so
      # require the owning process to be the desktop client itself.
      $owner = $null
      try { $owner = Get-Process -Id $child.Current.ProcessId -ErrorAction SilentlyContinue } catch { }
      if ($owner -and $owner.ProcessName -notlike '*DeepSeek Harness*') {
        $child = $walker.GetNextSibling($child)
        continue
      }
      $rect = $null
      try { $rect = $child.Current.BoundingRectangle } catch { }
      $area = 0
      if ($rect -and -not [double]::IsInfinity($rect.Width)) { $area = [int]$rect.Width * [int]$rect.Height }
      if ($area -gt $bestArea) { $best = @{ Handle = $handle; Title = $name }; $bestArea = $area }
    }
    $child = $walker.GetNextSibling($child)
  }
  if ($best) { return $best }

  $proc = Get-Process | Where-Object {
    $_.MainWindowHandle -ne 0 -and $_.ProcessName -like '*DeepSeek Harness*'
  } | Sort-Object StartTime | Select-Object -Last 1
  if ($proc) { return @{ Handle = [IntPtr]$proc.MainWindowHandle; Title = $proc.MainWindowTitle } }
  return $null
}
