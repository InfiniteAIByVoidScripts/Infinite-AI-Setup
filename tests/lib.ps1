# Helpers for the installer acceptance tests. Windows PowerShell 5.1.
# Everything here runs on a throw-away GitHub-hosted Windows VM, never on a user's PC.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing, UIAutomationClient, UIAutomationTypes

$script:Out = if ($env:IAI_TEST_OUT) { $env:IAI_TEST_OUT } else { Join-Path $PWD 'test-output' }
New-Item -ItemType Directory -Force -Path $script:Out | Out-Null
$script:Shot = 0
$script:Results = New-Object System.Collections.ArrayList

function Log([string]$Text) {
  $line = "[{0:HH:mm:ss}] {1}" -f (Get-Date), $Text
  Write-Host $line
  Add-Content -LiteralPath (Join-Path $script:Out 'log.txt') -Value $line -Encoding UTF8
}

function Result([string]$Name, [string]$Outcome, [string]$Detail = '') {
  [void]$script:Results.Add([pscustomobject]@{ Test = $Name; Result = $Outcome; Detail = $Detail })
  Log ("RESULT {0}: {1} {2}" -f $Name, $Outcome, $Detail)
  $script:Results | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $script:Out 'results.json') -Encoding UTF8
}

function Screenshot([string]$Name) {
  try {
    $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
    $bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($b.Location, [System.Drawing.Point]::Empty, $b.Size)
    $script:Shot++
    $file = Join-Path $script:Out ('{0:D3}-{1}.png' -f $script:Shot, ($Name -replace '[^\w-]', '_'))
    $bmp.Save($file, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
  } catch { Log "screenshot failed: $($_.Exception.Message)" }
}

$UIA = [System.Windows.Automation.AutomationElement]
$Tree = [System.Windows.Automation.TreeScope]
$AnyCond = [System.Windows.Automation.Condition]::TrueCondition

function Get-TopWindows {
  @($UIA::RootElement.FindAll($Tree::Children, $AnyCond) | ForEach-Object {
    try { [pscustomobject]@{ Name = $_.Current.Name; Pid = $_.Current.ProcessId; Element = $_ } } catch { }
  })
}

function Get-Texts($Element) {
  @($Element.FindAll($Tree::Descendants, $AnyCond) | ForEach-Object {
    try { "{0}|{1}" -f $_.Current.ControlType.ProgrammaticName.Replace('ControlType.', ''), $_.Current.Name } catch { }
  } | Where-Object { $_ -notmatch '\|$' })
}

function Find-Button($Element, [string]$Pattern, [switch]$AnyState) {
  foreach ($e in $Element.FindAll($Tree::Descendants, $AnyCond)) {
    try {
      if ($e.Current.ControlType -eq [System.Windows.Automation.ControlType]::Button -and ($AnyState -or $e.Current.IsEnabled) -and $e.Current.Name -match $Pattern) { return $e }
    } catch { }
  }
  return $null
}

function Press($Button) {
  $p = $Button.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
  $p.Invoke()
}

function Set-Check($Element, [string]$Pattern, [bool]$On) {
  foreach ($e in $Element.FindAll($Tree::Descendants, $AnyCond)) {
    try {
      if ($e.Current.ControlType -eq [System.Windows.Automation.ControlType]::CheckBox -and $e.Current.Name -match $Pattern) {
        $t = $e.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
        $isOn = $t.Current.ToggleState -eq [System.Windows.Automation.ToggleState]::On
        if ($isOn -ne $On) { $t.Toggle() }
        return $true
      }
    } catch { }
  }
  return $false
}

# NSIS draws plain Win32 controls; UI Automation reports its buttons as "Pane", so the wizard is
# driven through Win32: find the "Button" child windows by text and post BM_CLICK, as a mouse click does.
Add-Type -TypeDefinition @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
public static class IaiWin {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr p, EnumProc cb, IntPtr l);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsWindowEnabled(IntPtr h);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  static string Cls(IntPtr h) { var s = new StringBuilder(256); GetClassName(h, s, 256); return s.ToString(); }
  static string Txt(IntPtr h) { var s = new StringBuilder(1024); GetWindowText(h, s, 1024); return s.ToString(); }
  public static List<IntPtr> TopWindows(int pid) {
    var r = new List<IntPtr>();
    EnumWindows((h, l) => { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) r.Add(h); return true; }, IntPtr.Zero);
    return r;
  }
  public static string Title(IntPtr h) { return Txt(h); }
  // class|text|enabled|visible|handle for every child control.
  public static List<string> Children(IntPtr top) {
    var r = new List<string>();
    EnumChildWindows(top, (h, l) => { r.Add(Cls(h) + "|" + Txt(h).Replace("\r", " ").Replace("\n", " ") + "|" + IsWindowEnabled(h) + "|" + IsWindowVisible(h) + "|" + h.ToInt64()); return true; }, IntPtr.Zero);
    return r;
  }
  [DllImport("user32.dll")] public static extern int GetDlgCtrlID(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetParent(IntPtr h);
  // BM_CLICK is ignored while the dialog is not the active window (a hidden desktop, another window
  // in front). WM_COMMAND/BN_CLICKED to the button's parent is what the dialog receives on a click.
  public static void Click(long h) {
    var b = new IntPtr(h);
    int id = GetDlgCtrlID(b);
    PostMessage(GetParent(b), 0x0111, new IntPtr(id & 0xFFFF), b);
  }
  public static void SetCheck(long h, bool on) { SendMessage(new IntPtr(h), 0x00F1, new IntPtr(on ? 1 : 0), IntPtr.Zero); }
  public static bool Checked(long h) { return SendMessage(new IntPtr(h), 0x00F0, IntPtr.Zero, IntPtr.Zero).ToInt64() == 1; }
}
"@

function Get-Controls([IntPtr]$Top) {
  @([IaiWin]::Children($Top) | ForEach-Object {
    $f = $_ -split '\|'
    [pscustomobject]@{ Class = $f[0]; Text = ($f[1] -replace '&', ''); Enabled = $f[2] -eq 'True'; Visible = $f[3] -eq 'True'; Handle = [long]$f[4] }
  })
}

# Drives an NSIS wizard started from $Exe like a person would: Next, Install, then Finish.
# Message boxes are answered with $MessageBoxAnswer (Cancel = what a user without Docker does).
function Invoke-Wizard([string]$Exe, [int]$Minutes = 40, [string]$MessageBoxAnswer = 'Cancel', [bool]$RunAfter = $false, [string]$Label = 'wizard') {
  $proc = Start-Process -FilePath $Exe -PassThru
  $deadline = (Get-Date).AddMinutes($Minutes)
  $seen = New-Object System.Collections.ArrayList
  $last = ''
  $boxes = 0
  $clicks = 0
  while (-not $proc.HasExited -and (Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 2
    # On an upgrade the wizard hides itself and runs the installed version's uninstaller, a separate
    # process with its own wizard; a person clicks through that one too (app data stays unticked).
    $pids = @($proc.Id) + @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(uninstall|Un_[A-Z]|Au_)$' } | ForEach-Object Id)
    foreach ($top in @($pids | ForEach-Object { [IaiWin]::TopWindows($_) })) {
      $title = [IaiWin]::Title($top)
      $c = Get-Controls $top
      $visible = @($c | Where-Object { $_.Visible -and $_.Text })
      $sig = "$title :: " + (($visible | ForEach-Object { "$($_.Class):$($_.Text)" }) -join ' / ')
      if ($sig -ne $last) {
        $last = $sig
        [void]$seen.Add($sig)
        Log "page: $sig"
        Screenshot "$Label-page"
      }
      $buttons = @($c | Where-Object { $_.Class -eq 'Button' -and $_.Visible })
      # The wizard always carries NSIS's branding label (hidden or not); message boxes never do.
      $isWizard = [bool]($c | Where-Object { $_.Text -match 'Nullsoft Install System' -or ($_.Class -eq 'Button' -and $_.Text -match 'Back') })
      if (-not $isWizard) {
        $answer = $buttons | Where-Object { $_.Enabled -and $_.Text -eq $MessageBoxAnswer } | Select-Object -First 1
        if (-not $answer) { $answer = $buttons | Where-Object { $_.Enabled -and $_.Text -match '^(OK|Cancel|Close|Yes)$' } | Select-Object -First 1 }
        if ($answer) {
          $boxes++
          Log "message box '$title': $(($visible | ForEach-Object Text) -join ' / ') -> pressing $($answer.Text)"
          Screenshot "$Label-messagebox"
          [IaiWin]::Click($answer.Handle)
          Start-Sleep -Seconds 2
        }
        continue
      }
      $next = $buttons | Where-Object { $_.Enabled -and $_.Text -match '^(Next|Install|Uninstall|Finish|Close)' } | Select-Object -First 1
      if ($next) {
        if ($next.Text -match '^Finish') {
          foreach ($cb in @($buttons | Where-Object { $_.Text -match 'run INFINITE AI|desktop shortcut' })) {
            $want = if ($cb.Text -match 'run INFINITE AI') { $RunAfter } else { $true }
            if ([IaiWin]::Checked($cb.Handle) -ne $want) { [IaiWin]::SetCheck($cb.Handle, $want); Start-Sleep -Milliseconds 300 }
          }
          Screenshot "$Label-finish"
        }
        $clicks++
        Log "pressing '$($next.Text)'"
        [IaiWin]::Click($next.Handle)
        Start-Sleep -Seconds 2
      }
    }
  }
  $seen -join "`n" | Set-Content -LiteralPath (Join-Path $script:Out "$Label-pages.txt") -Encoding UTF8
  if (-not $proc.HasExited) { Screenshot "$Label-timeout"; Log "wizard still open after $Minutes minutes"; return [pscustomobject]@{ Code = $null; Pages = $seen; Boxes = $boxes; TimedOut = $true } }
  return [pscustomobject]@{ Code = $proc.ExitCode; Pages = $seen; Boxes = $boxes; TimedOut = $false }
}

# Evaluates JavaScript in a WebView2 page over the DevTools protocol.
function Invoke-Cdp([int]$Port, [string]$Expression) {
  $targets = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/json" -TimeoutSec 10
  $page = @($targets | Where-Object { $_.type -eq 'page' }) | Select-Object -First 1
  if (-not $page) { throw 'no page target' }
  $ws = New-Object System.Net.WebSockets.ClientWebSocket
  $ct = [Threading.CancellationToken]::None
  $ws.ConnectAsync([Uri]$page.webSocketDebuggerUrl, $ct).Wait(10000) | Out-Null
  $msg = @{ id = 1; method = 'Runtime.evaluate'; params = @{ expression = $Expression; returnByValue = $true; awaitPromise = $true } } | ConvertTo-Json -Compress -Depth 5
  $bytes = [Text.Encoding]::UTF8.GetBytes($msg)
  $ws.SendAsync((New-Object ArraySegment[byte] (, $bytes)), [System.Net.WebSockets.WebSocketMessageType]::Text, $true, $ct).Wait(10000) | Out-Null
  $buf = New-Object byte[] 1048576
  $sb = New-Object Text.StringBuilder
  do {
    $r = $ws.ReceiveAsync((New-Object ArraySegment[byte] (, $buf)), $ct)
    if (-not $r.Wait(15000)) { throw 'CDP timeout' }
    [void]$sb.Append([Text.Encoding]::UTF8.GetString($buf, 0, $r.Result.Count))
  } while (-not $r.Result.EndOfMessage)
  $ws.Dispose()
  $j = $sb.ToString() | ConvertFrom-Json
  return [pscustomobject]@{ Url = $page.url; Title = $page.title; Value = $j.result.result.value }
}

function Get-WebView2Version {
  foreach ($k in 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
                 'HKLM:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
                 'HKCU:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}') {
    $v = (Get-ItemProperty -LiteralPath $k -ErrorAction SilentlyContinue).pv
    if ($v -and $v -ne '0.0.0.0') { return "$v ($k)" }
  }
  return $null
}

function Describe-Machine {
  $os = Get-CimInstance Win32_OperatingSystem
  $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
  $sac = try { (Get-MpComputerStatus -ErrorAction Stop).SmartAppControlState } catch { 'unknown' }
  [ordered]@{
    os = "$($os.Caption) $($os.Version) build $($os.BuildNumber)"
    arch = $env:PROCESSOR_ARCHITECTURE
    user = "$env:USERNAME"; admin = $isAdmin
    webview2 = Get-WebView2Version
    smartAppControl = $sac
    winget = [bool](Get-Command winget -ErrorAction SilentlyContinue)
    docker = [bool](Get-Command docker -ErrorAction SilentlyContinue)
    git = [bool](Get-Command git -ErrorAction SilentlyContinue)
    node = [bool](Get-Command node -ErrorAction SilentlyContinue)
    freeDiskGB = [math]::Round((Get-PSDrive C).Free / 1GB, 1)
    screen = "$([System.Windows.Forms.SystemInformation]::VirtualScreen.Size)"
    interactive = [Environment]::UserInteractive
  }
}
