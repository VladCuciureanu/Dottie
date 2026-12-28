{ ... }: {
  programs.git = {
    enable = true;

    # Hosts choose how they sign; see hosts/darwin/razumikhin/git.nix.
    signing.format = null;

    settings = {
      user.name = "Vlad Cuciureanu";
      user.email = "vlad@cuciureanu.net";
      init.defaultBranch = "main";
      alias.restore-deleted = "!git restore $(git ls-files -d)";
    };
  };
}
