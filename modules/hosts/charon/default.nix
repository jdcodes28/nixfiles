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
    };

    services.mullvad-vpn.enable = true;

    system.stateVersion = "26.11";
  };
}
