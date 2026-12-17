# SayCode installer for Windows.
#
#   irm https://download.getsaywork.com/saycode/install.ps1 | iex
#
# Installs into %LOCALAPPDATA%\SayCode:
#   bin\saycode.exe          the SayCode agent (built from this repository)
#   companion\               @saywork/saycode: Saywork sign-in and SayCode's own tools
# and writes %USERPROFILE%\.saycode\config.toml (kept if it already exists).
# Every file comes from the release manifest and is checked against its SHA-256.
# Needs Node.js 22 or newer for the companion.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$Feed = if ($env:SAYCODE_FEED) { $env:SAYCODE_FEED } else { 'https://download.getsaywork.com/saycode/latest.json' }
$Root = Join-Path $env:LOCALAPPDATA 'SayCode'
$Bin = Join-Path $Root 'bin'
$Companion = Join-Path $Root 'companion'
$SayHome = if ($env:SAYCODE_AGENT_HOME) { $env:SAYCODE_AGENT_HOME } else { Join-Path $env:USERPROFILE '.saycode' }

function Say($text) { Write-Host "  $text" }

# 1. Node.js 22+ (the companion runs on it). Installed with winget when it is missing or too old.
function Get-NodeMajor { $n = Get-Command node -ErrorAction SilentlyContinue; if (-not $n) { return 0 }; return [int](((& node -p 'process.versions.node') -split '\.')[0]) }
if ((Get-NodeMajor) -lt 22) {
  $winget = Get-Command winget -ErrorAction SilentlyContinue
  if (-not $winget) { throw 'SayCode needs Node.js 22 or newer. Install it from https://nodejs.org and run this again.' }
  Say 'Installing Node.js (SayCode needs it)...'
  & winget install --id OpenJS.NodeJS.LTS -e --silent --accept-package-agreements --accept-source-agreements | Out-Null
  # This window does not see the new PATH yet: read it again from the registry.
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
  if ((Get-NodeMajor) -lt 22) { throw 'Node.js could not be installed automatically. Install it from https://nodejs.org and run this again.' }
}
$NodeExe = (Get-Command node).Source

# 2. The release manifest: version, file addresses and checksums.
Say 'Checking the latest SayCode...'
$manifest = Invoke-RestMethod $Feed
New-Item -ItemType Directory -Force -Path $Bin, $Companion, $SayHome | Out-Null

function Get-Verified($file, $target) {
  $temp = "$target.download"
  Invoke-WebRequest -Uri $file.url -OutFile $temp -UseBasicParsing
  $actual = (Get-FileHash -Algorithm SHA256 $temp).Hash.ToLowerInvariant()
  if ($actual -ne ([string]$file.sha256).ToLowerInvariant()) { Remove-Item $temp -Force; throw "The download of $($file.url) did not match its checksum. Nothing was changed." }
  Move-Item -Force $temp $target
}

# 3. The agent. Windows cannot overwrite a running program but can rename it: a running SayCode (a terminal session, a
# VS Code chat) keeps going on the renamed copy and every new start opens the new version, so an update never has to
# wait for everything to close. Copies set aside earlier are deleted once nothing runs them.
Say "Installing SayCode $($manifest.version)..."
$exe = Join-Path $Bin 'saycode.exe'
# One install at a time: the VS Code extension and a terminal install's own updater can each start one. A lock left
# by an install that stopped halfway counts for 15 minutes only.
$InstallLock = Join-Path $Root 'installing.lock'
if ((Test-Path $InstallLock) -and ((Get-Item $InstallLock).LastWriteTimeUtc -gt (Get-Date).ToUniversalTime().AddMinutes(-15))) { throw 'SayCode is already being updated. It will be ready in a few minutes.' }
Set-Content -Path $InstallLock -Value $PID
$zip = Join-Path $Root 'saycode.zip'
Get-Verified $manifest.files.windows $zip
$unpacked = Join-Path $Root 'unpacked'
if (Test-Path $unpacked) { Remove-Item -Recurse -Force $unpacked }
Expand-Archive -Path $zip -DestinationPath $unpacked -Force
Get-ChildItem -Path $Bin -Filter 'saycode.exe.old-*' -ErrorAction SilentlyContinue | ForEach-Object { Remove-Item -Force $_.FullName -ErrorAction SilentlyContinue }
if (Test-Path $exe) {
  try { Remove-Item -Force $exe -ErrorAction Stop }
  catch { Move-Item -Force $exe "$exe.old-$((Get-Date).ToUniversalTime().ToString('yyyyMMddHHmmss'))" }
}
Move-Item -Force (Join-Path $unpacked 'saycode.exe') $exe
Remove-Item -Recurse -Force $unpacked, $zip

# 4. The companion (sign-in + tools).
$tgz = Join-Path $Root 'companion.tgz'
Get-Verified $manifest.files.companion $tgz
& npm install --prefix $Companion --omit=dev --no-audit --no-fund $tgz | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Installing the SayCode companion with npm failed.' }
Remove-Item $tgz -Force
$CompanionRoot = Join-Path $Companion 'node_modules\@saywork\saycode'
$Cli = Join-Path $CompanionRoot 'bin\saycode.mjs'
$Tools = Join-Path $CompanionRoot 'mcp\saycode-tools.mjs'
if (-not (Test-Path $Cli) -or -not (Test-Path $Tools)) { throw 'The SayCode companion is missing files. Nothing was configured.' }

# 5. Configuration. A person's own config is never overwritten; the model catalog is SayCode's and always the release's.
function Write-Config($file, $name) {
  $target = Join-Path $SayHome $name
  if (Test-Path $target) { Say "Kept your $name."; return }
  $temp = Join-Path $Root "$name.template"
  Get-Verified $file $temp
  $text = [System.IO.File]::ReadAllText($temp)
  Remove-Item $temp -Force
  $esc = { param($p) $p.Replace('\', '\\') }
  $text = $text.Replace('{{SAYCODE_NODE}}', (& $esc $NodeExe)).Replace('{{SAYCODE_CLI}}', (& $esc $Cli)).Replace('{{SAYCODE_TOOLS}}', (& $esc $Tools)).Replace('{{SAYCODE_HOME}}', $SayHome.Replace('\', '/'))
  [System.IO.File]::WriteAllText($target, $text, (New-Object System.Text.UTF8Encoding($false)))
}
Write-Config $manifest.files.config 'config.toml'
Write-Config $manifest.files.pro 'pro.config.toml'
Get-Verified $manifest.files.models (Join-Path $SayHome 'models.json')

# 5b. SayCode's own engine files: the done-gate (type check, tests, page check before a turn may end), the guard
# against commands that cannot be undone, and the explorer/reviewer helpers. Refreshed on every install; a person's
# own hooks are kept (engine-config.mjs). The companion also refreshes them at every session start.
& $NodeExe $Cli engine-setup | Out-Null

# 6. PATH (current user only).
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not (($userPath -split ';') -contains $Bin)) {
  [Environment]::SetEnvironmentVariable('Path', (($userPath.TrimEnd(';'), $Bin) -join ';').TrimStart(';'), 'User')
  $env:Path = "$env:Path;$Bin"
}

# 7. What is installed, for updates (the VS Code extension and a later run of this script read it).
$installed = [ordered]@{ version = $manifest.version; installed = (Get-Date).ToUniversalTime().ToString('o'); node = $NodeExe; companion = $Cli; tools = $Tools }
[System.IO.File]::WriteAllText((Join-Path $Root 'version.json'), ($installed | ConvertTo-Json), (New-Object System.Text.UTF8Encoding($false)))
Remove-Item -Force $InstallLock -ErrorAction SilentlyContinue

# 8. Sign in once (the companion keeps it in Windows Credential Manager). Editors sign in their own way.
if (-not $env:SAYCODE_NO_LOGIN) {
  & $NodeExe $Cli token *> $null
  if ($LASTEXITCODE -ne 0) {
    Say 'Sign in to Saywork to finish:'
    & $NodeExe $Cli login
  }
}

Say ''
Say "SayCode $($manifest.version) is installed. Open a new terminal in your project and run: saycode"
