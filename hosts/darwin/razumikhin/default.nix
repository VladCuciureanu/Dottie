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
			"affinity"
			"chatgpt"
			"discord"
			"google-chrome"
			"google-drive"
			"obsidian"
			"prismlauncher"
			"rex-app"
			"rustdesk"
			"steam"
			"steamcmd"
			"stremio"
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
