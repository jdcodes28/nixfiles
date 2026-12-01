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
    collision
    czkawka
    file-roller
    gnome-calculator
    gnome-characters
    gnome-clocks
    gruvbox-plus-icons
    ((inputs.brave-previews.packages.${pkgs.stdenv.hostPlatform.system}.brave-origin-nightly.override {
      commandLineArgs = [
        " --enable-features=VaapiOnNvidiaGPUs"
      ];
    }).overrideAttrs (old: {
      preFixup = (old.preFixup or "") + pkgs.lib.optionalString (
        builtins.elem "nvidia" osConfig.services.xserver.videoDrivers
      ) ''
        # Browser-only workaround for nvidia-vaapi-driver's modifier crash:
        # https://github.com/elFarto/nvidia-vaapi-driver/issues/474
        gappsWrapperArgs+=(--set NVD_SINGLE_BUFFER 1)
      '';
    }))
    kdePackages.breeze
    kdePackages.breeze-gtk
    kdePackages.okular
    keepassxc
    krita
    loupe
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
    qbittorrent
    rofimoji
    rofi
    simple-scan
    telegram-desktop
    vesktop
    xwayland-satellite
    zathura
    zed-editor
  ];

  programs = {
    luciole = {
      enable = true;

      settings = {
        browser = {
          always_show_status_bar     = true;
          chooser_show_hidden        = true;
          chooser_show_preview       = true;
          directories_first          = true;
          expandable_folders         = true;
          hidden_last                = false;
          show_hidden                = true;
          single_click_location_edit = true;
          sort_by                    = "name";
          sort_descending            = false;
        };
      };
    };
  };

  imports = [
    inputs.luciole.homeModules.default
    ./firefox
    ./helix.nix
    ./hyprland
    ./noctalia
    ./obs
    ./umbriel
  ];
}
