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
  };
}
