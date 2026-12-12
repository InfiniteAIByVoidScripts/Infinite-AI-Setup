# INFINITE AI installation check
#
# For when the installer will not run or INFINITE AI will not open, so the app's own
# "Diagnostic report" (Settings > System Check) cannot be used. It only reads: it changes nothing,
# installs nothing and sends nothing. It writes INFINITE-AI-install-check.txt to your Desktop with
# your user name removed; read it, then share it only if you want to.
#
# Run it: open PowerShell (Start menu > type PowerShell > Enter) and paste
#   irm https://raw.githubusercontent.com/InfiniteAIByVoidScripts/Infinite-AI-Setup/main/diagnose.ps1 | iex
#
# Written to work in PowerShell's Constrained Language mode too (Smart App Control and some
# company policies switch it on): only built-in commands, no .NET types.

$lines = @()
function Add-Line($Text) { $script:lines += "$Text" }
function Get-Reg($Path, $Name) { try { (Get-ItemProperty -Path $Path -Name $Name -ErrorAction Stop).$Name } catch { $null } }

Add-Line "INFINITE AI installation check, $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
Add-Line 'Nothing was changed on this PC and nothing was sent anywhere.'
Add-Line ''

$nt = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$build = [int](Get-Reg $nt 'CurrentBuild')
$product = "$(Get-Reg $nt 'ProductName')"
if ($build -ge 22000) { $product = $product -replace 'Windows 10', 'Windows 11' }
Add-Line "Windows: $product $(Get-Reg $nt 'DisplayVersion') (build $build.$(Get-Reg $nt 'UBR'))"
Add-Line "Processor: $(Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment' 'PROCESSOR_ARCHITECTURE')"
Add-Line "PowerShell language mode: $($ExecutionContext.SessionState.LanguageMode)"

$sac = Get-Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' 'VerifiedAndReputablePolicyState'
$sacText = switch ($sac) { 0 { 'off' } 1 { 'ON: blocks apps without a trusted code signature, which includes this version of INFINITE AI' } 2 { 'evaluation mode: may block apps without a trusted code signature' } default { 'not present' } }
Add-Line "Smart App Control: $sacText"

$wv = $null
foreach ($k in 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
               'HKLM:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
               'HKCU:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}') {
  $v = Get-Reg $k 'pv'
  if ($v -and $v -ne '0.0.0.0') { $wv = $v; break }
}
Add-Line "WebView2 Runtime: $(if ($wv) { $wv } else { 'NOT INSTALLED (the installer adds it; it needs internet access)' })"
$free = try { [int]((Get-PSDrive -Name C -ErrorAction Stop).Free / 1GB) } catch { '?' }
Add-Line "Free space on C: $free GB"
Add-Line ''

$dir = Join-Path $env:LOCALAPPDATA 'INFINITE AI'
$exe = Join-Path $dir 'infinite-ai.exe'
Add-Line "Installed program: $(if (Test-Path -LiteralPath $exe) { "found, version $((Get-Item -LiteralPath $exe).VersionInfo.ProductVersion)" } else { 'not found' })"
$data = Join-Path $env:APPDATA 'com.voidscripts.infiniteai'
Add-Line "Data folder: $(if (Test-Path -LiteralPath $data) { 'found' } else { 'not created yet' })"

$downloads = Join-Path $env:USERPROFILE 'Downloads'
$setups = @(Get-ChildItem -LiteralPath $downloads -Filter 'Infinite-AI*Setup*.exe' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 3)
foreach ($s in $setups) {
  # certutil works in Constrained Language mode (Get-FileHash does not).
  $hash = ((& certutil.exe -hashfile $s.FullName SHA256 | Select-Object -Skip 1 -First 1) -replace '\s', '').ToLower()
  $zone = try { (Get-Content -LiteralPath $s.FullName -Stream Zone.Identifier -ErrorAction Stop) -join ' ' } catch { 'none' }
  Add-Line "Downloaded installer: $($s.Name), version $($s.VersionInfo.ProductVersion), $($s.Length) bytes, SHA-256 $hash, downloaded-from-internet mark: $zone"
}
if ($setups.Count -eq 0) { Add-Line 'Downloaded installer: none found in Downloads' }
Add-Line ''

foreach ($name in 'install.log', 'startup-error.log', 'crash.log') {
  $f = Join-Path $data "logs\$name"
  if (Test-Path -LiteralPath $f) {
    Add-Line "== $name (last lines)"
    Get-Content -LiteralPath $f -Tail 40 | ForEach-Object { Add-Line $_ }
    Add-Line ''
  }
}

# Programs Windows blocked (Smart App Control / App Control). Readable without administrator rights
# on most PCs; skipped quietly otherwise.
try {
  $blocked = @(Get-WinEvent -LogName 'Microsoft-Windows-CodeIntegrity/Operational' -MaxEvents 400 -ErrorAction Stop |
    Where-Object { ($_.Id -in 3033, 3077, 3089) -and $_.Message -match 'infinite' } | Select-Object -First 5)
  Add-Line "Windows blocked an INFINITE AI file (Code Integrity events): $(if ($blocked.Count) { 'YES' } else { 'no' })"
  foreach ($e in $blocked) { Add-Line "  $($e.TimeCreated) event $($e.Id): $((($e.Message -split "`n")[0]).Trim())" }
} catch { Add-Line 'Code Integrity events: could not be read on this PC' }

$text = ($lines -join "`r`n")
$text = $text.Replace($env:USERPROFILE, '%USERPROFILE%')
if ($env:USERNAME -and $env:USERNAME.Length -ge 3) { $text = $text.Replace($env:USERNAME, '<user>') }
$desk = Get-Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders' 'Desktop'
if (-not $desk) { $desk = Join-Path $env:USERPROFILE 'Desktop' }
$out = Join-Path $desk 'INFINITE-AI-install-check.txt'
if ($env:IAI_CHECK_OUT) { $out = $env:IAI_CHECK_OUT }
Set-Content -LiteralPath $out -Value $text -Encoding UTF8
Write-Output $text
Write-Output ''
Write-Output "Saved to $out"
