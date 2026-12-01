{
  inputs,
  pkgs,
  user,
  ...
}: {
  environment = {
    etc."xdg/menus/applications.menu".source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

    sessionVariables = {
      GTK_USE_PORTAL = "1";
      SSH_AUTH_SOCK  = "$HOME/.bitwarden-ssh-agent.sock";
    };
  };

  fonts = {
    packages = with pkgs; [
      fantasque-sans-mono
      inter
      nerd-fonts.iosevka
      noto-fonts
      stix-two
  	];

    enableDefaultPackages = true;

    fontconfig = {
      enable    = true;
      antialias = true;

      hinting = {
        enable   = true;
        autohint = false;
        style    = "full";
      };

      subpixel = {
        lcdfilter = "default";
        rgba      = "rgb";
      };
    };
  };

  programs = {
    hyprland = {
      enable          = true;
      withUWSM        = true;
      xwayland.enable = true;
    };

    niri.enable  = true;
    steam.enable = true;
    umbriel.enable = true;
  };

  security = {
    rtkit.enable  = true;
    polkit.enable = true;
  };

  services = {
    displayManager.noctalia-greeter = {
      enable = true;

      cursorTheme = {
        package = pkgs.callPackage ../home/programs/cursors.nix {
          win2xcur-src = inputs.win2xcur;

          packages = with pkgs; [
            bibata-cursors
          ];
        };

        name = "Bibata-Modern-Ice";
      };

      passwordlessSyncUsers = [ user ];
    };

    gnome = {
      gnome-keyring.enable = true;
      gcr-ssh-agent.enable = false;
    };

    tumbler.enable = true;

    xserver.xkb = {
      layout = "us";
      variant = "";
    };
  };

  xdg.portal = {
    enable = true;
    config.niri."org.freedesktop.impl.portal.FileChooser" = "luciole";
    config.umbriel."org.freedesktop.impl.portal.FileChooser" = "luciole";

    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
  };

  imports = [
    inputs.umbriel.nixosModules.default
    ./helium.nix
  ];
}
