{ inputs, ... }:
let
  cursors = pkgs: pkgs.callPackage ../../lib/cursors.nix {
    win2xcur-src = inputs.win2xcur;
    packages     = [ pkgs.bibata-cursors ];
  };
in
{
  flake.modules.nixos.desktop = { pkgs, ... }: {
    services.displayManager.noctalia-greeter.cursorTheme = {
      package = cursors pkgs;
      name    = "Bibata-Modern-Ice";
    };
  };

  flake.modules.homeManager.desktop = { pkgs, ... }: {
    home.packages = [ (cursors pkgs) ];

    programs.umbriel.settings.input.cursor = {
      theme         = "Bibata-Modern-Classic";
      size          = 24;
      follows_focus = true;
    };
  };
}
