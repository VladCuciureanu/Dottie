{ ... }: {
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      add_newline = false;
      command_timeout = 1000;
      format = "\$os\$username\$hostname\$kubernetes\$directory\$git_branch\$git_status";

      character = {
        success_symbol = "";
        error_symbol = "";
      };

      os = {
        format = "[\$symbol](bold white) ";
        disabled = false;
      };

      os.symbols = {
        Windows = "";
        Arch = "󰣇";
        Ubuntu = "";
        Macos = "󰀵";
        NixOS = "";
      };

      username = {
        style_user = "white bold";
        style_root = "black bold";
        format = "[\$user](\$style) ";
        disabled = false;
        show_always = true;
      };

      hostname = {
        ssh_only = false;
        format = "on [\$hostname](\$style) ";
        disabled = false;
        style = "202 bold";
      };

      directory = {
        truncation_length = 1;
        truncation_symbol = "…/";
        home_symbol = "󰋜 ~";
        read_only_style = "197";
        read_only = "  ";
        format = "at [\$path](\$style)[\$read_only](\$read_only_style) ";
      };

      git_branch = {
        symbol = " ";
        format = "via [\$symbol\$branch](\$style) ";
        truncation_symbol = "…/";
        style = "bold green";
      };

      git_status = {
        format = "([ \\( \$all_status\$ahead_behind\\)](\$style) )";
        style = "bold green";
        conflicted = "[ \${count}](red) ";
        up_to_date = "[󰘽](green) ";
        untracked = "[󰋗 \${count}](red) ";
        ahead = " \${count}";
        diverged = " \${ahead_count}  \${behind_count}";
        behind = " \${count}";
        stashed = "[ \${count}](green) ";
        modified = "[󰛿 \${count}](yellow) ";
        staged = "[󰐗 \${count}](green) ";
        renamed = "[󱍸 \${count}](yellow) ";
        deleted = "[󰍶 \${count}](red) ";
      };

      kubernetes = {
        format = "via [󱃾 \$context\\(\$namespace\\)](bold purple) ";
        disabled = true;
      };

      vagrant.disabled = true;
      docker_context.disabled = true;
      helm.disabled = true;
      python.disabled = true;
      nodejs.disabled = true;
      ruby.disabled = true;
      terraform.disabled = true;
    };
  };
}