{
  flake.modules.homeManager.desktop = { pkgs, ... }:
  let
    chromium-unmanaged = pkgs.symlinkJoin {
      name              = "chromium-unmanaged";
      paths             = [ pkgs.chromium ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        rm $out/bin/chromium
        makeWrapper ${pkgs.bubblewrap}/bin/bwrap $out/bin/chromium \
          --add-flags "--dev-bind / / --tmpfs /etc/chromium/policies ${pkgs.chromium}/bin/chromium"
      '';
    };
  in
  {
    home.packages = with pkgs; [
      adw-gtk3
      anki-bin
      bitwarden-desktop
      bleachbit
      chromium-unmanaged
      czkawka
      gruvbox-plus-icons
      kdePackages.okular
      keepassxc
      meld
      (mpv.override {
        scripts = with mpvScripts; [
          mpris
          thumbfast
          uosc
          videoclip
        ];
      })
      onlyoffice-desktopeditors
      qalculate-gtk
      qbittorrent
      rofimoji
      rofi
      signal-desktop
      swayimg
      telegram-desktop
      vesktop
      xwayland-satellite
      zathura
    ];

    programs.zed-editor = {
      enable = true;

      userSettings = {
        buffer_font_family = "MonoLisa Variable";
        buffer_font_size   = 15.0;
        buffer_line_height = "comfortable";
        cursor_shape       = "block";
        format_on_save     = "off";
        hard_tabs          = true;
        helix_mode         = true;
        show_whitespaces   = "all";
        ui_font_size       = 16;

        cursor_animation = {
          enabled = true;
        };

        git = {
          date_format = "locale";
        };

        theme = {
          mode  = "system";
          light = "Noctalia Light";
          dark  = "Noctalia Dark";
        };

        vim = {
          toggle_relative_line_numbers = true;
          use_smartcase_find           = true;
        };
      };
    };
  };
}
