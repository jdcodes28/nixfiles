{
  config,
  headless,
  lib,
  pkgs,
  ...
}:
let
  dots = "${config.home.homeDirectory}/dots/configs";
  sym = path: config.lib.file.mkOutOfStoreSymlink path;

  configs = {
    keepassxc    = "keepassxc";
    niri         = "niri";
    okularpartrc = "okularpartrc";
    rofi         = "rofi";
  };
in
{
  xdg.configFile = builtins.mapAttrs
  (name: subpath: {
    source = sym "${dots}/${subpath}";
    recursive = true;
  })
  configs;

  home.activation.removeDeadHmLinks = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
    run find "$HOME/.config" "$HOME/.local" -maxdepth 3 -xtype l \
      -lname '/nix/store/*-home-manager-files/*' -print -delete
  '';

  imports = [
    ./cli.nix
  ] ++ lib.optionals (!headless) [
    ./gui.nix
  ];
}
