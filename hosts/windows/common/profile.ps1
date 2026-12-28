# Shared PowerShell profile, matching the aliases in home/shell.nix.
# Works in PowerShell 7 and Windows PowerShell 5.1. Keep this file ASCII:
# 5.1 misreads other characters in files without a BOM.

$env:DOTFILES = (Resolve-Path "$PSScriptRoot\..\..\..").Path
$env:STARSHIP_CONFIG = "$env:DOTFILES\config\starship.toml"
$env:EDITOR = 'nvim'

# Navigation
function .. { Set-Location .. }
function ... { Set-Location ..\.. }
function .... { Set-Location ..\..\.. }
function ..... { Set-Location ..\..\..\.. }

# Directories
function dotfiles { Set-Location $env:DOTFILES }
function dots { Set-Location $env:DOTFILES }
function downloads { Set-Location "$HOME\Downloads" }
function dls { Set-Location "$HOME\Downloads" }
if ($ProjectsDir) {
    function projects { Set-Location $ProjectsDir }
    function prjs { Set-Location $ProjectsDir }
}

# Git. PowerShell's own gc (Get-Content) has to go first: aliases win over functions.
if (Test-Path Alias:gc) { Remove-Item Alias:gc -Force }
function g { git @args }
function gs { git status @args }
function gb { git branch @args }
function gc { git checkout @args }
function pull { git pull @args }
function push { git push @args }

# Shortcuts
function c { Clear-Host }

# pnpm
function pb { pnpm build @args }
function pd { pnpm dev @args }
function pf { pnpm format @args }
function pc { pnpm check-types @args }
function pl { pnpm lint @args }

# Tools that may not be installed yet
function Test-Tool($Name) { [bool](Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue) }

if (Test-Tool eza) {
    function l { eza --icons -lF @args }
    function la { eza --icons -lAF @args }
}
if (Test-Tool fnm) { fnm env --use-on-cd --shell powershell | Out-String | Invoke-Expression }
if (Test-Tool starship) { Invoke-Expression (& starship init powershell | Out-String) }
# zoxide replaces cd and hooks into the prompt, so it goes last
if (Test-Tool zoxide) { Invoke-Expression (& zoxide init powershell --cmd cd | Out-String) }

# Ctrl+P and Ctrl+N search history for what is already typed
if (Get-Module PSReadLine) {
    Set-PSReadLineKeyHandler -Chord Ctrl+p -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Chord Ctrl+n -Function HistorySearchForward
}
