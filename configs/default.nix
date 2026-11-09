{
	config,
	headless,
	lib,
	machineName,
	pkgs,
	user,
	...
}: {
	services = {
		fstrim.enable     = true;
		gvfs.enable       = true;
		pulseaudio.enable = false;

		pipewire = {
			enable            = true;
			alsa.enable       = true;
			alsa.support32Bit = true;
			pulse.enable      = true;
		};

		syncthing = {
			enable           = true;
			openDefaultPorts = true;
			user             = user;
		};
	};

	environment.shells = [ pkgs.nushell ];
	environment.systemPackages = with pkgs; [
		git
	];

	hardware = {
		graphics.enable = true;

		sane = {
			enable = true;
			extraBackends = [ pkgs.epkowa ];
		};
	};

	i18n.defaultLocale                 = "en_US.UTF-8";
	networking.networkmanager.enable   = true;
	nixpkgs.config.allowUnfree         = true;
	nix.settings.experimental-features = [ "nix-command" "flakes" ];

	users.users.${user} = {
		description  = user;
		extraGroups  = [ "networkmanager" "scanner" "wheel" ];
		isNormalUser = true;
		packages     = with pkgs; [];
		shell        = pkgs.nushell;
	};

	virtualisation.docker = {
		enable       = true;
		enableOnBoot = true;

		rootless = {
			enable            = true;
			setSocketVariable = true;
		};
	};

	imports = [
		./cli.nix
		./hardware/${machineName}.nix
		./machines/${machineName}.nix
	] ++ lib.optionals (!headless) [
		./gui.nix
	];
}
