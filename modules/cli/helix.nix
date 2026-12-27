{ inputs, ... }: {
  flake.modules.nixos.base.nix.settings = {
    extra-substituters        = [ "https://helix.cachix.org" ];
    extra-trusted-public-keys = [ "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs=" ];
  };

  flake.modules.homeManager.base = { pkgs, ... }: {
    programs.helix = {
      enable  = true;
      package = inputs.helix.packages.${pkgs.stdenv.hostPlatform.system}.default;

      settings = {
        theme = {
          dark  = "papercolor-dark";
          light = "papercolor-light";
        };

        editor = {
          bufferline   = "multiple";
          color-modes  = true;
          cursorline   = true;
          cursorcolumn = true;

          file-picker = {
            hidden      = false;
            parents     = false;
            ignore      = false;
            git-ignore  = false;
            git-global  = false;
            git-exclude = false;
          };

          indent-guides = {
            render    = true;
            character = "┊";
          };

          line-number       = "relative";
          soft-wrap.enable  = true;
          whitespace.render = "all";
        };
      };
    };
  };
}
