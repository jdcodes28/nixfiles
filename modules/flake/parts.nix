{ config, inputs, lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  imports = [ inputs.flake-parts.flakeModules.modules ];

  options = {
    username = mkOption {
      type = types.addCheck types.str (s:
        lib.assertMsg (s != "" && s != "USER")
          "Set `username` in modules/flake/parts.nix (cannot be empty or \"USER\")."
      );
      default = "";
    };

    configurations.nixos = mkOption {
      type = types.lazyAttrsOf (types.submodule {
        options.module = mkOption {
          type        = types.deferredModule;
          description = "The host's NixOS module.";
        };
      });
      default = { };
    };
  };

  config = {
    systems = [ "x86_64-linux" ];

    flake.nixosConfigurations = lib.mapAttrs
      (name: host: inputs.nixpkgs.lib.nixosSystem {
        modules = [
          host.module
          { networking.hostName = name; }
        ];
      })
      config.configurations.nixos;
  };
}
