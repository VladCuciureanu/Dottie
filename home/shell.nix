{ lib, config, ... }: {
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    history = {
      size = 32768;
      save = 32768;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      share = true;
    };

    shellAliases = {
      # Navigation
      ".."    = "cd ..";
      "..."   = "cd ../..";
      "...."  = "cd ../../..";
      "....." = "cd ../../../..";

      # Directories
      "dotfiles" = "cd $DOTFILES";
      "dots"     = "cd $DOTFILES";
      "library"  = "cd $HOME/Library";
      "downloads" = "cd $HOME/Downloads";
      "dls"      = "cd $HOME/Downloads";
      "projects" = "cd $HOME/Developer/Personal";
      "prjs"     = "cd $HOME/Developer/Personal";
      "work"     = "cd $HOME/Developer/Work";
      "wrk"      = "cd $HOME/Developer/Work";

      # Git
      "g"    = "git";
      "gs"   = "git status";
      "gb"   = "git branch";
      "gc"   = "git checkout";
      "pull" = "git pull";
      "push" = "git push";

      # Shortcuts
      "c" = "clear";

      # pnpm
      "pb" = "pnpm build";
      "pd" = "pnpm dev";
      "pf" = "pnpm format";
      "pc" = "pnpm check-types";
      "pl" = "pnpm lint";

      # eza
      "l"  = "eza --icons -lF";
      "la" = "eza --icons -lAF";
    };

    sessionVariables = {
      DOTFILES = "$HOME/.dotfiles";
      EDITOR = "nvim";
    };

    initContent = lib.mkMerge [
      (lib.mkBefore ''
        # Add directories to PATH without duplicates
        add_to_path() {
          if [[ -d "$1" ]] && [[ ":$PATH:" != *":$1:"* ]]; then
            export PATH="$1:$PATH"
          fi
        }
        add_to_path "$HOME/.node/bin"

        # Homebrew — adds brew CLI to PATH early
        if [[ -x /opt/homebrew/bin/brew ]]; then
          eval "$(/opt/homebrew/bin/brew shellenv)"
        fi
      '')
      ''

        # FNM setup
        eval "$(fnm env --use-on-cd)"

        # Go setup
        export GOPATH="$HOME/.go"
        add_to_path "$GOPATH/bin"

        # Keybindings
        bindkey -e
        bindkey '^p' history-search-backward
        bindkey '^n' history-search-forward
        bindkey '^[w' kill-region

        # Completion styling
        zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
        zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
        zstyle ':completion:*' menu no
        zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
        zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

        # LM Studio
        add_to_path "$HOME/.lmstudio/bin"

        # OrbStack
        [[ -f ~/.orbstack/shell/init.zsh ]] && source ~/.orbstack/shell/init.zsh 2>/dev/null
      ''
    ];

    oh-my-zsh = {
      enable = true;
      plugins = [
        "aws"
        "kubectl"
        "kubectx"
      ];
    };
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
    options = [ "--cmd" "cd" ];
  };

  programs.pyenv = {
    enable = true;
    enableZshIntegration = true;
    rootDirectory = "${config.home.homeDirectory}/.pyenv";
  };
}
