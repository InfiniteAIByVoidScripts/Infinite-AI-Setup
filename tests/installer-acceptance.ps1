# INFINITE AI installer acceptance test, run on a fresh GitHub-hosted Windows VM.
#
#   -Source public    download the installer exactly as a user does: from the website's Download
#                     button and from the GitHub "latest" link (both must be the same file)
#   -Source <path>    test a local installer file instead
#   -Scenario         fresh | no-webview2 | upgrade | standard-user | interrupted | offline
#
# Writes test-output\results.json, log.txt, the wizard's page texts and screenshots.
param(
  [string]$Source = 'public',
  [string]$Scenario = 'fresh',
  [string]$ExpectVersion = '',
  [string]$PreviousTag = 'v0.3.33'
)
. (Join-Path $PSScriptRoot 'lib.ps1')
$Repo = 'InfiniteAIByVoidScripts/Infinite-AI-Setup'
$Site = 'https://infiniteaibyvoidscripts.github.io/'
$work = Join-Path $env:RUNNER_TEMP 'iai'
New-Item -ItemType Directory -Force -Path $work | Out-Null
$InstallDir = Join-Path $env:LOCALAPPDATA 'INFINITE AI'
$Exe = Join-Path $InstallDir 'infinite-ai.exe'
$DataDir = Join-Path $env:APPDATA 'com.voidscripts.infiniteai'

$m = Describe-Machine
Log ("machine: " + ($m | ConvertTo-Json -Compress))
$m | ConvertTo-Json | Set-Content (Join-Path $script:Out 'machine.json')
Screenshot 'desktop-before'

function Get-Sha([string]$File) { (Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash.ToLower() }

# ---- 1. Download ----------------------------------------------------------------------------
function Get-PublicInstaller {
  $html = (Invoke-WebRequest -Uri $Site -UseBasicParsing -TimeoutSec 60).Content
  $link = [regex]::Matches($html, 'href="([^"]+\.exe)"') | ForEach-Object { $_.Groups[1].Value } | Select-Object -First 1
  if (-not $link) { Result 'Website download button' 'FAIL' 'no .exe link on the website'; throw 'no link' }
  Log "website download link: $link"
  $fromSite = Join-Path $work 'from-website.exe'
  Invoke-WebRequest -Uri $link -OutFile $fromSite -UseBasicParsing -TimeoutSec 600
  $fromGh = Join-Path $work 'Infinite-AI-Setup.exe'
  Invoke-WebRequest -Uri "https://github.com/$Repo/releases/latest/download/Infinite-AI-Setup.exe" -OutFile $fromGh -UseBasicParsing -TimeoutSec 600
  $sums = (Invoke-WebRequest -Uri "https://github.com/$Repo/releases/latest/download/SHA256SUMS.txt" -UseBasicParsing -TimeoutSec 60).Content
  if ($sums -is [byte[]]) { $sums = [Text.Encoding]::UTF8.GetString($sums) }
  # Listed as Infinite-AI-Setup.exe and/or the versioned name (the same file).
  $want = ([regex]::Match($sums, '(?im)^([0-9a-f]{64})\s+\*?Infinite-AI(-Setup|_[\d.]+_x64-setup)\.exe\s*$')).Groups[1].Value.ToLower()
  $a = Get-Sha $fromSite; $b = Get-Sha $fromGh
  Log "website file $a ($((Get-Item $fromSite).Length) bytes); GitHub file $b ($((Get-Item $fromGh).Length) bytes); SHA256SUMS.txt $want"
  if ($a -eq $b -and $b -eq $want) { Result 'Website and GitHub downloads identical, SHA-256 matches SHA256SUMS.txt' 'PASS' $b }
  else { Result 'Website and GitHub downloads identical, SHA-256 matches SHA256SUMS.txt' 'FAIL' "site $a / github $b / sums $want" }
  return $fromGh
}

if ($Source -eq 'public') { $installer = Get-PublicInstaller } else { $installer = (Resolve-Path $Source).Path }
$sig = Get-AuthenticodeSignature -LiteralPath $installer
$ver = (Get-Item -LiteralPath $installer).VersionInfo.ProductVersion
Log "installer: $installer version $ver signature $($sig.Status) $($sig.SignerCertificate.Subject)"
if ($ExpectVersion) {
  if ($ver -eq $ExpectVersion) { Result "Installer version is $ExpectVersion" 'PASS' } else { Result "Installer version is $ExpectVersion" 'FAIL' "found $ver" }
}

# ---- 2. Scenario preparation ------------------------------------------------------------------
# A fresh consumer PC has no Docker. The VM's own Docker engine (for Windows containers) is
# hidden so the installer and app see a PC without Docker.
function Hide-Docker {
  foreach ($s in 'docker', 'com.docker.service') { Stop-Service -Name $s -Force -ErrorAction SilentlyContinue }
  foreach ($d in "$env:ProgramFiles\Docker") { if (Test-Path $d) { Rename-Item $d "$d.hidden" -ErrorAction SilentlyContinue } }
  $env:Path = (($env:Path -split ';') | Where-Object { $_ -and $_ -notmatch 'Docker' }) -join ';'
  [Environment]::SetEnvironmentVariable('Path', ((([Environment]::GetEnvironmentVariable('Path', 'Machine')) -split ';') | Where-Object { $_ -and $_ -notmatch 'Docker' }) -join ';', 'Machine')
  Log "docker hidden: $([bool](Get-Command docker -ErrorAction SilentlyContinue))"
}
Hide-Docker

function Remove-WebView2 {
  $roots = @("${env:ProgramFiles(x86)}\Microsoft\EdgeWebView\Application", "$env:ProgramFiles\Microsoft\EdgeWebView\Application")
  foreach ($r in $roots) {
    $setup = Get-ChildItem -Path $r -Filter setup.exe -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($setup) {
      Log "uninstalling WebView2 with $($setup.FullName)"
      Start-Process -FilePath $setup.FullName -ArgumentList '--uninstall', '--msedgewebview', '--system-level', '--verbose-logging', '--force-uninstall' -Wait
    }
  }
  Start-Sleep 5
  $v = Get-WebView2Version
  Log "WebView2 after removal: $v"
  return (-not $v)
}

if ($Scenario -eq 'no-webview2') {
  if (Remove-WebView2) { Result 'WebView2 removed before install (scenario set-up)' 'PASS' } else { Result 'WebView2 removed before install (scenario set-up)' 'FAIL' 'still registered' }
}

if ($Scenario -eq 'upgrade') {
  $prev = Join-Path $work 'previous.exe'
  Invoke-WebRequest -Uri "https://github.com/$Repo/releases/download/$PreviousTag/Infinite-AI-Setup.exe" -OutFile $prev -UseBasicParsing
  Log "installing previous $PreviousTag silently"
  # 0.3.33's installer also installs Docker Desktop and waits for it; 1 minute is enough here.
  $env:INFINITE_AI_DOCKER_WAIT_MINUTES = '1'
  $t0 = Get-Date
  $p = Start-Process -FilePath $prev -ArgumentList '/S' -Wait -PassThru
  Remove-Item Env:\INFINITE_AI_DOCKER_WAIT_MINUTES
  Log "previous install exit $($p.ExitCode) after $([int]((Get-Date) - $t0).TotalSeconds) s; version $((& $Exe --print-version | Out-String).Trim())"
  # Use the old version once, as a customer would, so it creates its settings and database.
  $old = Start-Process -FilePath $Exe -PassThru
  Start-Sleep 25
  Stop-Process -Id $old.Id -Force -ErrorAction SilentlyContinue
  Start-Sleep 3
  Log "previous version ran $(if ($old.HasExited) { 'and was closed' } else { '(still running)' })"
  # User data the upgrade must keep: settings, conversations database, a workspace file.
  New-Item -ItemType Directory -Force -Path $DataDir | Out-Null
  $marker = Join-Path $DataDir 'acceptance-user-file.txt'
  Set-Content -LiteralPath $marker -Value "kept $(Get-Date -Format o)"
  $before = Get-ChildItem -LiteralPath $DataDir -Recurse -File | ForEach-Object { "{0} {1}" -f $_.FullName.Substring($DataDir.Length), (Get-Sha $_.FullName) }
  $before | Set-Content (Join-Path $script:Out 'data-before.txt')
}

# ---- Silent update from the previous version (what the in-app updater runs) ---------------------
# 0.3.33 left setup\setup-components.ps1 in the install folder; updates overwrite files but do not
# delete them, so from 0.3.35 the installer removes it.
if ($Scenario -eq 'silent-update') {
  $prev = Join-Path $work 'previous.exe'
  Invoke-WebRequest -Uri "https://github.com/$Repo/releases/download/$PreviousTag/Infinite-AI-Setup.exe" -OutFile $prev -UseBasicParsing
  $env:INFINITE_AI_DOCKER_WAIT_MINUTES = '1'
  $p = Start-Process -FilePath $prev -ArgumentList '/S' -Wait -PassThru
  Remove-Item Env:\INFINITE_AI_DOCKER_WAIT_MINUTES
  $left = Join-Path (Split-Path $Exe) 'setup\setup-components.ps1'
  $before = Test-Path $left
  Log "previous $PreviousTag installed (exit $($p.ExitCode)), version $((& $Exe --print-version | Out-String).Trim()), leftover present: $before"
  $q = Start-Process -FilePath $installer -ArgumentList '/S' -Wait -PassThru
  $v = (& $Exe --print-version | Out-String).Trim()
  $after = Test-Path $left
  $il = Join-Path $DataDir 'logs\install.log'
  $logText = if (Test-Path $il) { Get-Content $il -Raw } else { '' }
  if (Test-Path $il) { Copy-Item $il $script:Out }
  $ok = ($q.ExitCode -eq 0) -and (-not $ExpectVersion -or $v -eq $ExpectVersion) -and $before -and -not $after -and ($logText -match 'removed setup')
  Result "[silent-update] Silent update from $PreviousTag; old setup script removed" $(if ($ok) { 'PASS' } else { 'FAIL' }) "exit $($q.ExitCode), version $v, leftover before $before, after $after"
  $script:Results | Format-Table -AutoSize | Out-String -Width 300 | Write-Host
  if (@($script:Results | Where-Object Result -eq 'FAIL').Count -gt 0) { exit 1 }
  exit 0
}

# ---- Standard (non-administrator) Windows account --------------------------------------------------
# A throw-away local account on this throw-away VM. The installer runs as that user, silently (a
# wizard cannot be clicked in another user's session), and must install into that user's profile
# without administrator rights.
if ($Scenario -eq 'standard-user') {
  $name = 'iaistd'
  $pw = 'Iai-' + [guid]::NewGuid().ToString('N').Substring(0, 14) + '!a1'
  & net.exe user $name $pw /add /y | Out-Null
  $isAdmin = (& net.exe localgroup Administrators) -match "^$name$"
  Log "standard user created; in Administrators: $([bool]$isAdmin)"
  $cred = New-Object System.Management.Automation.PSCredential($name, (ConvertTo-SecureString $pw -AsPlainText -Force))
  $dir = 'C:\iai-std'; New-Item -ItemType Directory -Force $dir | Out-Null
  Copy-Item $installer (Join-Path $dir 'setup.exe') -Force
  & icacls.exe $dir /grant "${name}:(OI)(CI)RX" | Out-Null
  $p = Start-Process -FilePath (Join-Path $dir 'setup.exe') -ArgumentList '/S' -Credential $cred -LoadUserProfile -WorkingDirectory $dir -Wait -PassThru
  $uexe = "C:\Users\$name\AppData\Local\INFINITE AI\infinite-ai.exe"
  $ulog = "C:\Users\$name\AppData\Roaming\com.voidscripts.infiniteai\logs\install.log"
  Log "standard-user install exit $($p.ExitCode); exe $(Test-Path $uexe)"
  $vout = Join-Path $dir 'ver.txt'
  $q = Start-Process -FilePath $uexe -ArgumentList '--print-version' -Credential $cred -WorkingDirectory $dir -RedirectStandardOutput $vout -Wait -PassThru -ErrorAction SilentlyContinue
  $v = if (Test-Path $vout) { (Get-Content $vout -Raw).Trim() } else { '' }
  if (Test-Path $ulog) { Copy-Item $ulog (Join-Path $script:Out 'standard-user-install.log') }
  $logText = if (Test-Path $ulog) { Get-Content $ulog -Raw } else { '' }
  if (-not $isAdmin -and $p.ExitCode -eq 0 -and (Test-Path $uexe) -and $v -and ($logText -match 'result ok')) {
    Result '[standard-user] Installs without administrator rights; program starts' 'PASS' "version $v; install.log result ok"
  } else {
    Result '[standard-user] Installs without administrator rights; program starts' 'FAIL' "admin $([bool]$isAdmin), exit $($p.ExitCode), exe $(Test-Path $uexe), version '$v', log: $(($logText -split "`n" | Select-Object -Last 3) -join ' / ')"
  }
  & net.exe user $name /delete | Out-Null
  $script:Results | Format-Table -AutoSize | Out-String -Width 300 | Write-Host
  if (@($script:Results | Where-Object Result -eq 'FAIL').Count -gt 0) { exit 1 }
  exit 0
}

# ---- 3. Install --------------------------------------------------------------------------------
$started = Get-Date
if ($Scenario -eq 'interrupted') {
  # Stop the installer part-way (as a power cut or a closed window would), then run it again.
  $p = Start-Process -FilePath $installer -ArgumentList '/S' -PassThru
  Start-Sleep -Milliseconds 1500
  if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force; Log 'installer stopped part-way' } else { Log 'installer finished before it could be stopped' }
  Start-Sleep 2
  Log "after interruption: exe present $(Test-Path $Exe)"
}
if ($Scenario -eq 'offline') {
  New-NetFirewallRule -DisplayName 'iai-offline' -Direction Outbound -Action Block -RemoteAddress Internet | Out-Null
  Log 'outbound internet blocked'
}

$w = Invoke-Wizard -Exe $installer -Minutes 45 -MessageBoxAnswer 'Cancel' -RunAfter $false -Label "$Scenario-install"
$secs = [int]((Get-Date) - $started).TotalSeconds
Log "wizard finished: exit $($w.Code), $($w.Boxes) message box(es), $secs s, timed out $($w.TimedOut)"
if ($Scenario -eq 'offline') { Remove-NetFirewallRule -DisplayName 'iai-offline' }

$installed = Test-Path -LiteralPath $Exe
if (-not $w.TimedOut -and $w.Code -eq 0 -and $installed) { Result "[$Scenario] Installer wizard completes" 'PASS' "exit 0 in $secs s, $($w.Boxes) message box(es)" }
else { Result "[$Scenario] Installer wizard completes" 'FAIL' "exit $($w.Code), exe present $installed, timed out $($w.TimedOut), $($w.Boxes) message box(es), $secs s" }

if ($installed) {
  $v = (& $Exe --print-version | Out-String).Trim()
  Log "installed version: $v"
  if ($ExpectVersion -and $v -ne $ExpectVersion) { Result "[$Scenario] Installed version" 'FAIL' "found $v" } else { Result "[$Scenario] Installed version" 'PASS' $v }
  $logs = Join-Path $DataDir 'logs'
  if (Test-Path $logs) { Copy-Item -Path (Join-Path $logs '*') -Destination $script:Out -ErrorAction SilentlyContinue }
  $il = Join-Path $logs 'install.log'
  if (Test-Path $il) {
    $t = Get-Content $il -Raw
    if ($t -match 'result ok') { Result "[$Scenario] Installer verified its own work (install.log result ok)" 'PASS' ((($t -split "`n") | Where-Object { $_ -match 'stage|WebView2|program starts' }) -join ' / ') }
    else { Result "[$Scenario] Installer verified its own work (install.log result ok)" 'FAIL' $t }
  }
}

# ---- 4. Upgrade: user data kept ------------------------------------------------------------------
if ($Scenario -eq 'upgrade') {
  $after = Get-ChildItem -LiteralPath $DataDir -Recurse -File | ForEach-Object { "{0} {1}" -f $_.FullName.Substring($DataDir.Length), (Get-Sha $_.FullName) }
  $after | Set-Content (Join-Path $script:Out 'data-after.txt')
  $markerKept = (Get-Content -LiteralPath (Join-Path $DataDir 'acceptance-user-file.txt') -ErrorAction SilentlyContinue) -match '^kept'
  $db = @($before | Where-Object { $_ -match '\.(sqlite3|sqlite|db) ' })
  if ($db.Count -eq 0) { Log 'no database before the upgrade' }
  $dbKept = @($db | Where-Object { $after -contains $_ }).Count -eq $db.Count
  if ($markerKept -and $dbKept -and $db.Count -gt 0) { Result '[upgrade] User data kept (file and database unchanged)' 'PASS' "$($db.Count) database file(s) identical" }
  else { Result '[upgrade] User data kept (file and database unchanged)' 'FAIL' "marker $markerKept, database identical $dbKept" }
}

# ---- 5. Launch -------------------------------------------------------------------------------------
if ($installed) {
  $env:WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS = '--remote-debugging-port=9333'
  $app = Start-Process -FilePath $Exe -PassThru
  Remove-Item Env:\WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS
  $text = $null; $err = ''
  for ($i = 0; $i -lt 40 -and -not $text; $i++) {
    Start-Sleep 3
    if ($app.HasExited) { $err = "the app exited with code $($app.ExitCode)"; break }
    try { $r = Invoke-Cdp 9333 'document.body ? document.body.innerText : ""'; if ("$($r.Value)".Trim().Length -gt 20) { $text = $r } } catch { $err = $_.Exception.Message }
  }
  Start-Sleep 8
  Screenshot "$Scenario-app"
  if ($text) {
    $r2 = Invoke-Cdp 9333 'document.body.innerText'
    "$($r2.Value)" | Set-Content (Join-Path $script:Out "$Scenario-app-text.txt") -Encoding UTF8
    Result "[$Scenario] App opens and shows its interface" 'PASS' ("{0} - {1}" -f $r2.Url, (("$($r2.Value)" -replace '\s+', ' ').Substring(0, [Math]::Min(160, "$($r2.Value)".Length))))
    # The Diagnostic report (Settings > System Check) through the same command the button uses.
    try {
      $rp = Invoke-Cdp 9333 "window.__TAURI_INTERNALS__.invoke('install_diagnostics_export')"
      $file = "$($rp.Value)"
      if ($file -and (Test-Path -LiteralPath $file)) {
        $body = Get-Content -LiteralPath $file -Raw
        Copy-Item -LiteralPath $file (Join-Path $script:Out "$Scenario-diagnostic-report.txt")
        $leak = $body -match [regex]::Escape($env:USERNAME)
        $ok = ($body -match '== Windows') -and ($body -match 'WebView2 Runtime: .*working') -and ($body -match 'install\.log') -and -not $leak
        Result "[$Scenario] Diagnostic report exported, redacted" $(if ($ok) { 'PASS' } else { 'FAIL' }) "$((Get-Item -LiteralPath $file).Length) bytes; user name present: $leak"
      } else { Result "[$Scenario] Diagnostic report exported, redacted" 'FAIL' "no file: $file" }
    } catch { Result "[$Scenario] Diagnostic report exported, redacted" 'FAIL' $_.Exception.Message }
  } else {
    # DevTools not reachable (some WebView2 versions ignore the port argument): read the window's
    # text through Windows UI Automation instead, as a screen reader does.
    $uiText = ''
    for ($i = 0; $i -lt 10 -and -not $app.HasExited; $i++) {
      $win = Get-TopWindows | Where-Object { $_.Pid -eq $app.Id -and $_.Name -match 'INFINITE AI' } | Select-Object -First 1
      if ($win) { $uiText = (Get-Texts $win.Element) -join ' / ' }
      if ($uiText -match 'Welcome to INFINITE AI|What are we building|Start setup|Workspace') { break }
      Start-Sleep 3
    }
    $uiText | Set-Content (Join-Path $script:Out "$Scenario-app-uia.txt") -Encoding UTF8
    if ($uiText -match 'Welcome to INFINITE AI|What are we building|Start setup|Workspace') {
      Result "[$Scenario] App opens and shows its interface" 'PASS' ("read through UI Automation (DevTools: $err) - " + $uiText.Substring(0, [Math]::Min(200, $uiText.Length)))
      Result "[$Scenario] Diagnostic report exported, redacted" 'NOT TESTED' 'needs DevTools, not reachable with this WebView2 version'
    } else {
    $wins = (Get-TopWindows | Where-Object { $_.Pid -eq $app.Id } | ForEach-Object Name) -join ', '
    Result "[$Scenario] App opens and shows its interface" 'FAIL' "$err; windows: $wins; UI text: $uiText"
    $se = Join-Path $DataDir 'logs\startup-error.log'
    if (Test-Path $se) { Copy-Item $se $script:Out }
    }
  }
  if (-not $app.HasExited) {
    # Closing the window like a user (the app may keep a tray/background process; stop by PID only).
    Stop-Process -Id $app.Id -Force -ErrorAction SilentlyContinue
  }
}
if ($Scenario -eq 'no-webview2') {
  $v = Get-WebView2Version
  if ($v) { Result '[no-webview2] Installer installed WebView2' 'PASS' $v } else { Result '[no-webview2] Installer installed WebView2' 'FAIL' 'not registered after install' }
}

$script:Results | Format-Table -AutoSize | Out-String -Width 300 | Write-Host
if (@($script:Results | Where-Object Result -eq 'FAIL').Count -gt 0) { exit 1 }
exit 0
