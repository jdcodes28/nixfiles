{ config, ... }:
let
  user = config.username;
in
{
  flake.modules.nixos.base = { pkgs, ... }: {
    environment.shells       = [ pkgs.nushell ];
    users.users.${user}.shell = pkgs.nushell;
  };

  flake.modules.homeManager.base.programs.nushell = {
    enable = true;

    shellAliases = {
      oc   = "opencode2";
      vi   = "hx";
      vim  = "hx";
      nano = "hx";
    };

    extraConfig = ''
      $env.config = {
        show_banner: false,
        completions: {
          case_sensitive: false,
          quick: true,
          partial: true,
          algorithm: "fuzzy",
          external: {
            enable: true,
            max_results: 100,
          }
        },
      }

      fastfetch --logo-color-1 "38;2;0;255;255" --logo-color-2 "38;2;255;0;255" --logo-color-3 "38;2;255;255;0" --logo-color-4 "38;2;0;255;255" --logo-color-5 "38;2;255;0;255" --logo-color-6 "38;2;255;255;0"
    '';
  };
}
