{
	config,
	headless,
	lib,
	machineName,
	pkgs,
	user,
	...
}: {
	environment.shells = [ pkgs.nushell ];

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

	programs = {
		nh = {
			enable = true;

			clean = {
				enable = true;
				extraArgs = "--keep-since 3d --keep 5 --no-gc";
			};
		};

		ssh = {
			startAgent = true;
			agentPKCS11Whitelist = "${config.security.tpm2.pkcs11.package}/lib/*,/run/current-system/sw/lib/*";
		};
	};

	services = {
		bootvine.enable = true;

		fast-nix-gc = {
			enable          = true;
			automatic       = true;
			dates           = "Sun 19:00";
			deleteOlderThan = "5d";
			keepRecent      = "3d";
		};

		fast-nix-optimise = {
			enable    = true;
			automatic = true;
			dates     = "Sun 20:00";
		};

		fstrim.enable     = true;
		gvfs.enable       = true;

		kmscon = {
			enable = true;
			config.font-name = "JetBrainsMono Nerd Font Mono";
		};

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
			dataDir          = "/home/${user}";
			configDir        = "/home/${user}/.local/state/syncthing";
		};
	};

	security = {
		polkit.enable  = true;
		rtkit.enable   = true;
		sudo-rs.enable = true;

		tpm2 = {
			enable = true;
			pkcs11.enable = true;
			tctiEnvironment.enable = true;
		};
	};

	users.users.${user} = {
		description  = user;

		extraGroups  = [
			"networkmanager"
			"scanner"
			"tss"
			"wheel"
		];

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
