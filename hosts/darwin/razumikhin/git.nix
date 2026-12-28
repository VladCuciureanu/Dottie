# Commit signing with this Mac's SSH keys. The private keys stay in 1Password,
# which asks before it signs.
{ config, lib, ... }: let
  githubKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC9PGxA39wk3TqV8iu7H13rKnrHYjSivto7xCljhf1AF";
  gitlabKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG35iWQPTslyXCsS2gmPxxn1g1fl+JqPaESHJ1ETgPNh";

  # Every key that signs my commits, so git can verify them on this Mac.
  signers = [
    githubKey
    gitlabKey
    # Frank
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP6xqelAXzPelA5Z/PUDBFdWWbBJe+6oZbKzHUFhfB3V"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG9Mp+KHC3ndULM68e/2wJnI8dxewB1EOa9cv8/g5tZ5"
  ];
in {
  # GitLab's published host key
  programs.ssh.knownHosts."gitlab.com".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAfuCHKVTjquxvt6CM6tdG4SLp1Btn/nOeHHE5UOzRdf";

  home-manager.users.${config.system.primaryUser} = {
    xdg.configFile."git/allowed_signers".text = lib.concatMapStrings
      (key: "vlad@cuciureanu.net,vlad.cuciureanu@* namespaces=\"git\" ${key}\n") signers;

    programs.git = {
      signing = {
        format = lib.mkForce "ssh";
        key = githubKey;
        signByDefault = true;
        signer = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
      };
      settings.gpg.ssh.allowedSignersFile = "~/.config/git/allowed_signers";

      includes = [
        {
          condition = "hasconfig:remote.*.url:git@gitlab.com:*/**";
          contents.user.signingKey = gitlabKey;
        }
      ];
    };
  };
}
