# Apps for Frank, installed with winget. Nothing is ever uninstalled.
#   Id           winget ID to install
#   InstalledAs  other winget ID the same app may already be installed under
#   Command      skip the app if this command already exists
@{
    Packages = @(
        # Shell and command line
        @{ Id = 'Microsoft.PowerShell' }
        @{ Id = 'Microsoft.WindowsTerminal' }
        @{ Id = 'Starship.Starship'; Command = 'starship' }
        @{ Id = 'eza-community.eza'; Command = 'eza' }
        @{ Id = 'sharkdp.bat'; Command = 'bat' }
        @{ Id = 'sharkdp.fd'; Command = 'fd' }
        @{ Id = 'BurntSushi.ripgrep.MSVC'; Command = 'rg' }
        @{ Id = 'ajeetdsouza.zoxide'; Command = 'zoxide' }
        @{ Id = 'junegunn.fzf'; Command = 'fzf' }
        @{ Id = 'Neovim.Neovim'; Command = 'nvim' }
        @{ Id = 'jqlang.jq'; Command = 'jq' }
        @{ Id = 'Gyan.FFmpeg.Essentials'; Command = 'ffmpeg' }

        # Development
        @{ Id = 'Git.Git' }
        @{ Id = 'GitHub.cli' }
        @{ Id = 'GLab.GLab' }
        @{ Id = 'Microsoft.VisualStudioCode' }
        @{ Id = 'JetBrains.Toolbox' }
        @{ Id = 'Docker.DockerDesktop' }
        @{ Id = 'DBeaver.DBeaver.Community' }
        @{ Id = 'OpenJS.NodeJS' }
        @{ Id = 'Schniz.fnm'; Command = 'fnm' }
        @{ Id = 'GoLang.Go' }
        @{ Id = 'Python.Python.3.14' }
        @{ Id = 'astral-sh.uv'; Command = 'uv' }
        @{ Id = 'Rustlang.Rustup' }
        @{ Id = 'Microsoft.DotNet.SDK.10' }
        @{ Id = 'EclipseAdoptium.Temurin.25.JDK' }

        # AI tools
        @{ Id = 'Anthropic.Claude' }
        @{ Id = 'Anthropic.ClaudeCode'; Command = 'claude' }
        @{ Id = 'OpenAI.ChatGPT' }
        @{ Id = 'Anomaly.OpenCode.Desktop' }

        # Everyday
        @{ Id = 'AgileBits.1Password' }
        @{ Id = 'Google.Chrome.EXE'; InstalledAs = 'Google.Chrome' }
        @{ Id = '7zip.7zip' }
        @{ Id = 'Microsoft.PowerToys'; InstalledAs = 'XP89DCGQ3K6VLD' }
        @{ Id = 'Tailscale.Tailscale' }
        @{ Id = 'VideoLAN.VLC' }
        @{ Id = 'OBSProject.OBSStudio' }
        @{ Id = 'BlenderFoundation.Blender' }
        @{ Id = 'WinDirStat.WinDirStat' }
    )
}
