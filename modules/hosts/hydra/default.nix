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

      disk = {
        device               = "/dev/disk/by-id/nvme-Samsung_SSD_960_PRO_2TB_S3EXNX0JC03065H";
        luksBypassWorkqueues = true;
      };
    };

    boot = {
      kernelParams = [ "systemd.tpm2_wait=false" ];

      kernel.sysctl = {
        "vm.dirty_bytes"            = 268435456;
        "vm.dirty_background_bytes" = 67108864;
      };
    };

    system.stateVersion = "26.11";
  };
}
