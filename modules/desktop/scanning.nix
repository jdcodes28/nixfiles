{ config, ... }: {
  flake.modules.nixos.desktop = { pkgs, ... }: {
    hardware.sane = {
      enable        = true;
      extraBackends = [ pkgs.epkowa ];
    };

    users.users.${config.username}.extraGroups = [ "scanner" ];
  };

  flake.modules.homeManager.desktop = { pkgs, ... }: {
    home.packages = [ pkgs.simple-scan ];
  };
}
