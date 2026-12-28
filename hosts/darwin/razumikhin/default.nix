# Host: Razumikhin (macOS)
# Apply with: darwin-rebuild switch --flake .#Razumikhin
{ ... }: {
  imports = [
    ../common
    ./git.nix
  ];

  networking.hostName = "Razumikhin";
  system.primaryUser = "vlad.cuciureanu";

	homebrew = {
		casks = [
			"discord"
			"slack"
			"steam"
			"steamcmd"
			"unity-hub"
			"warp"
		];

		brews = [
			"exiftool"
			"ffmpeg"
			"ghostscript"
			"smartmontools"
			"wget"
		];
	};
}
