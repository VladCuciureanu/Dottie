# Host: Razumikhin (macOS)
# Apply with: darwin-rebuild switch --flake .#Razumikhin
{ ... }: {
  imports = [
    ../common
  ];

  networking.hostName = "Razumikhin";
  system.primaryUser = "vlad.cuciureanu";

	homebrew = {
		taps = [
			"vjeantet/tap"
		];

		casks = [
			"discord"
		];

		brews = [
			"alerter"
		];
	};
}
