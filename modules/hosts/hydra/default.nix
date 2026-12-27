{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  configurations.nixos.hydra.module = {
    imports = [
      nixos.base
      nixos.desktop
    ];

    host = {
      gpu        = "nvidia";
      formFactor = "desktop";

      monitors = [
        { name = "HDMI-A-1"; width = 2560; height = 1440; refresh = 144; }
        { name = "DP-2";     width = 3840; height = 2160; refresh = 160; hdr = true; primary = true; }
        { name = "DP-1";     width = 2560; height = 1440; refresh = 240; }
      ];
    };

    boot = {
      initrd.luks.devices."luks-531371b7-b7c3-42f3-8f49-6a9e80594f3c".bypassWorkqueues = true;

      kernelParams = [ "systemd.tpm2_wait=false" ];

      kernel.sysctl = {
        "vm.dirty_bytes"            = 268435456;
        "vm.dirty_background_bytes" = 67108864;
      };
    };

    system.stateVersion = "26.11";
  };
}
