{
  flake.modules.nixos.base.services.kmscon.config.font-name = "OpenMono Nerd";

  flake.modules.nixos.desktop = { pkgs, ... }: {
    fonts = {
      enableDefaultPackages = true;

      packages = with pkgs; [
        fantasque-sans-mono
        inter
        noto-fonts
        openmono
        openmono-nerd
        stix-two
      ];

      fontconfig = {
        enable    = true;
        antialias = true;

        defaultFonts = {
          monospace = [ "OpenMono" ];
          serif     = [ "STIX Two Text" ];
          sansSerif = [ "Inter" ];
        };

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
  };

  flake.modules.homeManager.desktop.dconf = {
    enable = true;

    settings."org/gnome/desktop/interface" = {
      document-font-name = "Inter 11";
      font-name          = "Inter 11";
    };
  };
}
