{
  inputs,
  osConfig,
  pkgs,
  user,
  ...
}: {
  home.packages = with pkgs; [
    (pkgs.callPackage ./cursors.nix {
      win2xcur-src = inputs.win2xcur;

      packages = with pkgs; [
        bibata-cursors
      ];
    })
    adw-gtk3
    anki
    bitwarden-desktop
    bleachbit
    (pkgs.symlinkJoin {
      name = "chromium-unmanaged";
      paths = [ pkgs.chromium ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        rm $out/bin/chromium
        makeWrapper ${pkgs.bubblewrap}/bin/bwrap $out/bin/chromium \
          --add-flags "--dev-bind / / --tmpfs /etc/chromium/policies ${pkgs.chromium}/bin/chromium"
      '';
    })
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
    simple-scan
    swayimg
    telegram-desktop
    vesktop
    xwayland-satellite
    zathura
  ];

  programs = {
    luciole = {
      enable = true;

      settings = {
        browser = {
          always_show_status_bar     = true;
          background_opacity         = 0.9;
          chooser_show_hidden        = true;
          chooser_show_preview       = true;
          date_format                = "relative";
          directories_first          = true;
          expandable_folders         = true;
          group_by                   = "type";
          hidden_last                = false;
          show_hidden                = true;
          single_click_location_edit = true;
          sort_by                    = "name";
          sort_descending            = false;
        };
      };
    };

    zed-editor = {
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

  imports = [
    inputs.luciole.homeModules.default
    ./firefox
    ./helix.nix
    ./noctalia
    ./obs
    ./umbriel
  ];
}
