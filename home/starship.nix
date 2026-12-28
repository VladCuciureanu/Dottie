{ lib, ... }: {
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    # Kept as TOML so the Windows setup can use the same file
    settings = lib.importTOML ../config/starship.toml;
  };
}
