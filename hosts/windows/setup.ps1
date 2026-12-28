<#
.SYNOPSIS
    Sets up a Windows PC from this repo. Shows what it would do unless you add -Apply.
.EXAMPLE
    .\setup.ps1                  # preview only, changes nothing
    .\setup.ps1 -Apply           # install apps and link settings
    .\setup.ps1 -Apply -SkipApps # settings only
.NOTES
    Never uninstalls or upgrades anything. A file it changes is first copied to
    ~\.dotfiles-backup\<time>. Safe to run again. Keep this file ASCII (see common\profile.ps1).
#>
[CmdletBinding()]
param(
    [string]$HostName = $env:COMPUTERNAME,
    [switch]$Apply,
    [switch]$SkipApps,
    # For trying it out: treat this folder as the home directory
    [string]$TestRoot
)

Set-StrictMode -Version 2
$ErrorActionPreference = 'Stop'

$common = Join-Path $PSScriptRoot 'common'
$hostDir = Join-Path $PSScriptRoot $HostName.ToLower()
$repo = (Resolve-Path "$PSScriptRoot\..\..").Path
if ($HostName -eq 'common' -or -not (Test-Path $hostDir)) { throw "No Windows setup for '$HostName' in $PSScriptRoot" }

if ($TestRoot) {
    $homeDir = (New-Item -ItemType Directory -Force $TestRoot).FullName
    $documents = "$homeDir\Documents"
    $localAppData = "$homeDir\AppData\Local"
} else {
    $homeDir = $HOME
    $documents = [Environment]::GetFolderPath('MyDocuments')
    $localAppData = $env:LOCALAPPDATA
}
$backupDir = "$homeDir\.dotfiles-backup\$(Get-Date -Format 'yyyy-MM-dd-HHmmss')"
$utf8 = New-Object System.Text.UTF8Encoding $false
$script:failed = @()

function Write-Step($Status, $Text) {
    $color = @{ ok = 'DarkGray'; change = 'Green'; would = 'Cyan'; check = 'Yellow'; failed = 'Red' }[$Status]
    Write-Host ('  {0,-7} {1}' -f $Status, $Text) -ForegroundColor $color
}

# Runs $Action with -Apply, otherwise only says what it would do.
# $Action sees this function's variables first, so don't use $Text or $Action inside it.
function Invoke-Change($Text, [scriptblock]$Action) {
    if (-not $Apply) { Write-Step would $Text; return }
    try { & $Action; Write-Step change $Text }
    catch { Write-Step failed "$Text - $($_.Exception.Message)"; $script:failed += $Text }
}

function Backup-Item($Path) {
    if (-not (Test-Path $Path)) { return }
    $target = Join-Path $backupDir $Path.Substring([IO.Path]::GetPathRoot($Path).Length)
    New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
    Copy-Item $Path $target
}

function Read-Text($Path) {
    if (Test-Path $Path) { [IO.File]::ReadAllText($Path) } else { '' }
}

function Write-Text($Path, $Text) {
    New-Item -ItemType Directory -Force (Split-Path $Path) | Out-Null
    Backup-Item $Path
    [IO.File]::WriteAllText($Path, $Text, $utf8)
}

# --- Apps ---------------------------------------------------------------
if (-not $SkipApps) {
    Write-Host "`nApps"
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw 'winget is missing. Install "App Installer" from the Microsoft Store.' }
    $installed = winget list --accept-source-agreements --disable-interactivity | Out-String -Width 1000
    if ($LASTEXITCODE -ne 0) { throw 'winget could not list the installed apps.' }

    foreach ($package in (Import-PowerShellDataFile "$hostDir\packages.psd1").Packages) {
        $id = $package.Id
        $ids = @($id) + @($package['InstalledAs'] | Where-Object { $_ })
        $found = $ids | Where-Object { $installed -match "(?m)(^|\s)$([regex]::Escape($_))(\s|$)" }
        $command = $package['Command']
        if ($found -or ($command -and (Get-Command $command -CommandType Application -ErrorAction SilentlyContinue))) {
            Write-Step ok $id
            continue
        }
        Invoke-Change "install $id" {
            winget install --id $id --exact --source winget --no-upgrade --accept-source-agreements --accept-package-agreements --disable-interactivity | Out-Host
            if ($LASTEXITCODE -ne 0) { throw "winget exit code $LASTEXITCODE" }
        }
    }
}

# --- PowerShell profile -------------------------------------------------
# One line in each profile loads the repo's file, so edits in the repo apply right away.
Write-Host "`nPowerShell profile"
$loadLine = ". '$("$hostDir\profile.ps1".Replace("'", "''"))'"
foreach ($folder in 'PowerShell', 'WindowsPowerShell') {
    $path = "$documents\$folder\Microsoft.PowerShell_profile.ps1"
    $existing = Read-Text $path
    if ($existing.Contains($loadLine)) { Write-Step ok $path; continue }
    if ($existing -and -not $existing.EndsWith("`n")) { $existing += "`r`n" }
    $newProfile = "$existing$loadLine`r`n"
    Invoke-Change "load the repo's profile from $path" { Write-Text $path $newProfile }
}

# --- Git ----------------------------------------------------------------
Write-Host "`nGit"
$gitConfig = "$homeDir\.gitconfig"
$include = "$common\gitconfig".Replace('\', '/')
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Step check 'Git is not available yet. Open a new terminal after it is installed and run this again.'
} elseif ((Test-Path $gitConfig) -and (@(git config --file $gitConfig --get-all include.path) -contains $include)) {
    Write-Step ok $gitConfig
} else {
    Invoke-Change "include the repo's Git settings from $gitConfig" {
        Backup-Item $gitConfig
        git config --file $gitConfig --add include.path $include
        if ($LASTEXITCODE -ne 0) { throw "git exit code $LASTEXITCODE" }
    }
}

# --- SSH ----------------------------------------------------------------
# A copy, because Windows' SSH refuses config files that other accounts can edit.
Write-Host "`nSSH"
$sshConfig = "$homeDir\.ssh\config"
$wanted = Read-Text "$common\ssh_config"
$current = Read-Text $sshConfig
if ($current.Replace("`r", '').Trim() -eq $wanted.Replace("`r", '').Trim()) {
    Write-Step ok $sshConfig
} else {
    $verb = if ($current) { 'replace (after a backup)' } else { 'create' }
    Invoke-Change "$verb $sshConfig" { Write-Text $sshConfig $wanted }
}

# --- Neovim -------------------------------------------------------------
Write-Host "`nNeovim"
$nvim = "$localAppData\nvim"
$nvimSource = "$repo\config\nvim"
$item = Get-Item $nvim -Force -ErrorAction SilentlyContinue
if ($item -and $item.LinkType -and @($item.Target) -contains $nvimSource) {
    Write-Step ok $nvim
} elseif ($item) {
    Write-Step check "$nvim already exists. Move it away to use the repo's config."
} else {
    Invoke-Change "link $nvim to $nvimSource" {
        New-Item -ItemType Directory -Force $localAppData | Out-Null
        New-Item -ItemType Junction -Path $nvim -Target $nvimSource | Out-Null
    }
}

# --- Things only you can do ---------------------------------------------
Write-Host "`nBy hand"
foreach ($file in 'id_ed25519_github.pub', 'id_ed25519_gitlab.pub', 'allowed_signers') {
    $path = "$homeDir\.ssh\$file"
    if (Test-Path $path) { Write-Step ok $path } else { Write-Step check "$path is missing. Git signing and SSH need it." }
}
$agent = Get-Service ssh-agent -ErrorAction SilentlyContinue
if ($agent -and $agent.Status -eq 'Running' -and $agent.StartType -eq 'Automatic') { Write-Step ok 'ssh-agent service' }
else { Write-Step check 'The ssh-agent service is not running automatically. As administrator: Set-Service ssh-agent -StartupType Automatic; Start-Service ssh-agent' }

if (-not $Apply) { Write-Host "`nPreview only, nothing was changed. Add -Apply to do it.`n" }
elseif ($script:failed) { Write-Host "`n$($script:failed.Count) step(s) failed, see above.`n" -ForegroundColor Red; exit 1 }
else { Write-Host "`nDone. Open a new terminal to use it.`n" }
