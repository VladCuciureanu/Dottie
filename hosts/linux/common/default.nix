# Shared Linux home-manager config.
# All Linux hosts import this.
{ ... }: {
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
}
