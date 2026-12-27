{ inputs, ... }: {
  flake.modules.nixos.base = {
    imports = [ inputs.fast-nix-gc.nixosModules.default ];

    nixpkgs.config.allowUnfree = true;

    nix.settings = {
      experimental-features     = [ "nix-command" "flakes" ];
      extra-substituters        = [ "https://cache.xinux.uz" ];
      extra-trusted-public-keys = [ "cache.xinux.uz:BXCrtqejFjWzWEB9YuGB7X2MV4ttBur1N8BkwQRdH+0=" ];
    };

    programs.nh = {
      enable = true;

      clean = {
        enable    = true;
        extraArgs = "--keep-since 3d --keep 5 --no-gc";
      };
    };

    services = {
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
    };
  };
}
