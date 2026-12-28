{ ... }: {
  imports = [
    ./packages.nix
    ./shell.nix
    ./neovim.nix
    ./git.nix
    ./starship.nix
  ];

  home.stateVersion = "24.11";
  programs.home-manager.enable = true;
}
