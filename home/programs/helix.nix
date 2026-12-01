{
  inputs,
  pkgs,
  ...
}: {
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
}
