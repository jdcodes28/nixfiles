{ config, inputs, ... }:
let
  user = config.username;
  hm   = config.flake.modules.homeManager;
in
{
  flake.modules.nixos.base = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    users.users.${user} = {
      description  = user;
      isNormalUser = true;
      extraGroups  = [ "tss" "wheel" ];
    };

    home-manager = {
      useGlobalPkgs        = true;
      useUserPackages      = true;
      users.${user}.imports = [ hm.base ];
    };
  };

  flake.modules.nixos.desktop = {
    home-manager.users.${user}.imports = [ hm.desktop ];
  };

  flake.modules.homeManager.base = {
    home = {
      username      = user;
      homeDirectory = "/home/${user}";
      stateVersion  = "26.11";
    };
  };
}
