{
  flake.modules.nixos.desktop = { pkgs, ... }: {
    environment = {
      sessionVariables.GTK_USE_PORTAL = "1";
    };

    hardware.graphics.enable = true;

    programs = {
      kdeconnect.enable = true;
      steam.enable      = true;
    };

    services = {
      gnome = {
        gnome-keyring.enable = true;
        gcr-ssh-agent.enable = false;
      };

      gvfs.enable    = true;
      tumbler.enable = true;

      xserver.xkb = {
        layout  = "us";
        variant = "";
      };
    };

    xdg.portal = {
      enable = true;

      extraPortals = with pkgs; [
        xdg-desktop-portal-gnome
        xdg-desktop-portal-gtk
      ];
    };
  };
}
