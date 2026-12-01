# SayCode installer for Windows.
#
#   irm https://getsaywork.com/saycode/install.ps1 | iex
#
# Installs into %LOCALAPPDATA%\SayCode:
#   bin\saycode.exe          the SayCode agent (built from this repository)
#   companion\               @saywork/saycode: Saywork sign-in and SayCode's own tools
# and writes %USERPROFILE%\.saycode\config.toml (kept if it already exists).
# Needs Node.js 22 or newer for the companion.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$Site = if ($env:SAYCODE_SITE) { $env:SAYCODE_SITE } else { 'https://getsaywork.com' }
$Root = Join-Path $env:LOCALAPPDATA 'SayCode'
$Bin = Join-Path $Root 'bin'
$Companion = Join-Path $Root 'companion'
$SayHome = if ($env:SAYCODE_AGENT_HOME) { $env:SAYCODE_AGENT_HOME } else { Join-Path $env:USERPROFILE '.saycode' }

function Say($text) { Write-Host "  $text" }

# 1. Node.js 22+ (the companion runs on it).
$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node) { throw 'SayCode needs Node.js 22 or newer. Install it from https://nodejs.org and run this again.' }
$major = [int](((& node -p 'process.versions.node') -split '\.')[0])
if ($major -lt 22) { throw "SayCode needs Node.js 22 or newer; this computer has $major. Update it from https://nodejs.org and run this again." }
$NodeExe = $node.Source

# 2. The release manifest: version, file names and checksums.
Say 'Checking the latest SayCode...'
$manifest = Invoke-RestMethod "$Site/saycode/latest.json"
New-Item -ItemType Directory -Force -Path $Bin, $Companion, $SayHome | Out-Null

function Get-Verified($url, $sha256, $target) {
  $temp = "$target.download"
  Invoke-WebRequest -Uri $url -OutFile $temp -UseBasicParsing
  $actual = (Get-FileHash -Algorithm SHA256 $temp).Hash.ToLowerInvariant()
  if ($actual -ne $sha256.ToLowerInvariant()) { Remove-Item $temp -Force; throw "The download of $url did not match its checksum. Nothing was installed." }
  Move-Item -Force $temp $target
}

# 3. The agent.
Say "Installing SayCode $($manifest.version)..."
Get-Verified $manifest.windows.url $manifest.windows.sha256 (Join-Path $Bin 'saycode.exe')

# 4. The companion (sign-in + tools), from the same site.
$tgz = Join-Path $Root 'companion.tgz'
Get-Verified $manifest.companion.url $manifest.companion.sha256 $tgz
& npm install --prefix $Companion --omit=dev --no-audit --no-fund $tgz | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Installing the SayCode companion with npm failed.' }
Remove-Item $tgz -Force
$CompanionRoot = Join-Path $Companion 'node_modules\@saywork\saycode'
$Cli = Join-Path $CompanionRoot 'bin\saycode.mjs'
$Tools = Join-Path $CompanionRoot 'mcp\saycode-tools.mjs'
if (-not (Test-Path $Cli) -or -not (Test-Path $Tools)) { throw 'The SayCode companion is missing files. Nothing was configured.' }

# 5. Configuration (a person's own edits are never overwritten).
function Write-Config($name) {
  $target = Join-Path $SayHome $name
  if (Test-Path $target) { Say "Kept your $name."; return }
  $text = (Invoke-WebRequest -Uri "$Site/saycode/$name" -UseBasicParsing).Content
  $esc = { param($p) $p.Replace('\', '\\') }
  $text = $text.Replace('{{SAYCODE_NODE}}', (& $esc $NodeExe)).Replace('{{SAYCODE_CLI}}', (& $esc $Cli)).Replace('{{SAYCODE_TOOLS}}', (& $esc $Tools)).Replace('{{SAYCODE_HOME}}', $SayHome.Replace('\', '/'))
  [System.IO.File]::WriteAllText($target, $text, (New-Object System.Text.UTF8Encoding($false)))
}
Write-Config 'config.toml'
Write-Config 'pro.config.toml'
# The model catalog is SayCode's own, not the person's: always the release's copy.
Invoke-WebRequest -Uri "$Site/saycode/models.json" -OutFile (Join-Path $SayHome 'models.json') -UseBasicParsing

# 6. PATH (current user only).
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not (($userPath -split ';') -contains $Bin)) {
  [Environment]::SetEnvironmentVariable('Path', (($userPath.TrimEnd(';'), $Bin) -join ';').TrimStart(';'), 'User')
  $env:Path = "$env:Path;$Bin"
}

# 7. Sign in once (the companion keeps it in Windows Credential Manager).
& $NodeExe $Cli token *> $null
if ($LASTEXITCODE -ne 0) {
  Say 'Sign in to Saywork to finish:'
  & $NodeExe $Cli login
}

Say ''
Say "SayCode $($manifest.version) is installed. Open a new terminal in your project and run: saycode"
