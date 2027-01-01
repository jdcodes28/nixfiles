{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  configurations.nixos.charon.module = {
    imports = [
      nixos.base
      nixos.desktop
    ];

    host = {
      gpu        = "amd";
      formFactor = "laptop";

      monitors = [
        { name = "eDP-1"; width = 1920; height = 1080; refresh = 60; }
      ];

      disk = {
        device   = "/dev/disk/by-id/nvme-WDC_WDS100T2B0C-00PXH0_21356G804029";
        # Adjust to match RAM if you want hibernation.
        swapSize = "16G";
      };
    };

    services.mullvad-vpn.enable = true;

    system.stateVersion = "26.11";
  };
}
