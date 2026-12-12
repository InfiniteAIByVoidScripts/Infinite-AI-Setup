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

# Drives an NSIS wizard started from $Exe like a person would: Next, Install, then Finish.
# Message boxes are answered with $MessageBoxAnswer (Cancel = what a user without Docker does).
# Returns the installer's exit code and every page text it saw.
function Invoke-Wizard([string]$Exe, [int]$Minutes = 40, [string]$MessageBoxAnswer = 'Cancel', [bool]$RunAfter = $false, [string]$Label = 'wizard') {
  $proc = Start-Process -FilePath $Exe -PassThru
  $deadline = (Get-Date).AddMinutes($Minutes)
  $seen = New-Object System.Collections.ArrayList
  $lastPage = ''
  $boxes = 0
  while (-not $proc.HasExited -and (Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 3
    $wins = Get-TopWindows | Where-Object { $_.Pid -eq $proc.Id }
    foreach ($w in $wins) {
      $texts = Get-Texts $w.Element
      $page = ($texts | Where-Object { $_ -match '^(Text|Edit|List|ListItem)\|' } | Select-Object -First 40) -join "`n"
      $sig = "$($w.Name)`n$page"
      if ($sig -ne $lastPage) {
        $lastPage = $sig
        [void]$seen.Add("== window '$($w.Name)'`n" + ($texts -join "`n"))
        Log "page: $($w.Name) :: $((($texts | Select-Object -First 12) -join ' / '))"
        Screenshot "$Label-page"
      }
      # A message box (no Next/Install/Finish buttons).
      # The wizard always has a Back button (sometimes disabled); a message box never does.
      $isWizard = [bool](Find-Button $w.Element 'Back' -AnyState)
      $next = Find-Button $w.Element '^(Next|Install|Finish|Close)'
      if (-not $isWizard -and (Find-Button $w.Element '^(OK|Cancel|Retry|Yes|No)$')) {
        $boxes++
        Log "message box: $(((Get-Texts $w.Element) -join ' / '))"
        Screenshot "$Label-messagebox"
        $answer = Find-Button $w.Element "^$MessageBoxAnswer$"
        if (-not $answer) { $answer = Find-Button $w.Element '^(OK|Cancel)$' }
        if ($answer) { Press $answer }
        continue
      }
      if ($next) {
        if ($next.Current.Name -match '^Finish') {
          [void](Set-Check $w.Element 'run INFINITE AI' $RunAfter)
          [void](Set-Check $w.Element 'desktop shortcut' $true)
          Screenshot "$Label-finish"
        }
        Press $next
      }
    }
  }
  if (-not $proc.HasExited) { Screenshot "$Label-timeout"; Log "wizard still open after $Minutes minutes"; return [pscustomobject]@{ Code = $null; Pages = $seen; Boxes = $boxes; TimedOut = $true } }
  $seen -join "`n`n" | Set-Content -LiteralPath (Join-Path $script:Out "$Label-pages.txt") -Encoding UTF8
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
  $msg = @{ id = 1; method = 'Runtime.evaluate'; params = @{ expression = $Expression; returnByValue = $true } } | ConvertTo-Json -Compress -Depth 5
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
