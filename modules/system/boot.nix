{ inputs, ... }: {
  flake.modules.nixos.base = { pkgs, ... }: {
    imports = [ inputs.bootvine.nixosModules.default ];

    nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];

    nix.settings = {
      extra-substituters        = [ "https://cache.lantian.pub/lantian" ];
      extra-trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
    };

    boot = {
      kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;

      loader = {
        efi.canTouchEfiVariables = true;

        limine = {
          enable         = true;
          maxGenerations = 10;

          secureBoot = {
            enable                = true;
            autoGenerateKeys      = true;
            autoEnrollKeys.enable = true;
          };
        };
      };
    };

    services.bootvine.enable = true;
  };
}
