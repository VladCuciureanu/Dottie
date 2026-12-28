{ ... }: {
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    withPython3 = false;
    withRuby = false;
  };

  # Symlink the NvChad config directory
  xdg.configFile."nvim".source = ../config/nvim;
}
