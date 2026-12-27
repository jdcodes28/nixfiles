{
  flake.modules.homeManager.base = { lib, ... }: {
    home.activation.removeDeadHmLinks = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
      for dir in "$HOME/.config" "$HOME/.local"; do
        if [ -d "$dir" ]; then
          run find "$dir" -maxdepth 3 -xtype l \
            -lname '/nix/store/*-home-manager-files/*' -print -delete
        fi
      done
    '';
  };

  flake.modules.homeManager.desktop = { config, ... }:
  let
    dots = "${config.home.homeDirectory}/dots/configs";
  in
  {
    xdg.configFile = builtins.mapAttrs
      (_: subpath: {
        source    = config.lib.file.mkOutOfStoreSymlink "${dots}/${subpath}";
        recursive = true;
      })
      {
        keepassxc    = "keepassxc";
        niri         = "niri";
        okularpartrc = "okularpartrc";
        rofi         = "rofi";
        swayimg      = "swayimg";
      };
  };
}
