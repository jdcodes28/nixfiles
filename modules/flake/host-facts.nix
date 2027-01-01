{ lib, ... }:
let
  inherit (lib) mkOption types;

  monitor = types.submodule {
    options = {
      name    = mkOption { type = types.str; example = "DP-1"; };
      width   = mkOption { type = types.int; };
      height  = mkOption { type = types.int; };
      refresh = mkOption { type = types.int; };
      scale   = mkOption { type = types.float; default = 1.0; };
      hdr     = mkOption { type = types.bool;  default = false; };
      primary = mkOption { type = types.bool;  default = false; description = "Focus at startup."; };
    };
  };

  disk = types.submodule {
    options = {
      device = mkOption {
        type        = types.nullOr types.str;
        default     = null;
        example     = "/dev/disk/by-id/nvme-Samsung_SSD_990_PRO_...";
        description = "Target disk for disko. Null leaves partitioning to hardware.nix or a custom per-host disko module.";
      };

      espSize = mkOption {
        type        = types.str;
        default     = "2G";
        description = "Size of the EFI System Partition (/boot).";
      };

      swapSize = mkOption {
        type        = types.nullOr types.str;
        default     = null;
        example     = "16G";
        description = "Optional Btrfs swapfile size inside the encrypted root.";
      };

      luksBypassWorkqueues = mkOption {
        type        = types.bool;
        default     = false;
        description = "Bypass dm-crypt workqueues (useful on fast NVMe drives).";
      };
    };
  };
in
{
  flake.modules.nixos.base.options.host = {
    gpu = mkOption {
      type = types.enum [ "amd" "intel" "nvidia" ];
    };

    formFactor = mkOption {
      type    = types.enum [ "desktop" "laptop" ];
      default = "desktop";
    };

    monitors = mkOption {
      type        = types.listOf monitor;
      default     = [ ];
      description = "Physical monitors from left to right.";
    };

    disk = mkOption {
      type    = disk;
      default = { };
    };
  };
}
