{ inputs, ... }: {
  flake.modules.nixos.desktop = { config, lib, pkgs, ... }:
  let
    nvidia = config.host.gpu == "nvidia";
    base   = inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default;

    sharedBookmarks = import ../../lib/bookmarks.nix {
      mkFolder   = name: children: { inherit name children; };
      mkBookmark = name: url: { inherit name url; };
    };

    heliumPkg =
      if nvidia then
        pkgs.symlinkJoin {
          name              = "helium-nvidia";
          paths             = [ base ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/helium \
              --set NVD_SINGLE_BUFFER 1
          '';
          meta = (base.meta or { }) // { mainProgram = "helium"; };
        }
      else
        base;
  in
  {
    imports = [ inputs.helium.nixosModules.helium ];

    programs.helium = {
      enable  = true;
      package = heliumPkg;
      flags   = lib.optionals nvidia [
        "--enable-features=WaylandWindowDecorations,AcceleratedVideoDecodeLinuxGL,VaapiOnNvidiaGPUs"
      ];

      extensions = {
        ublock = {
          id      = "blockjmkbacgjkknlgpkjjiijinjdanf";
          pin     = true;
          install = false;
        };

        addy = {
          id  = "iadbdpnoknmbdeolbapdackdcogdmjpe";
          pin = true;
        };

        xposed = {
          id  = "oodhljjldjdhcdopjpmfgbaoibpancfk";
          pin = true;
        };

        privacynotes = {
          id  = "bloonbldcmkoebhiihhmocolilhaemmd";
          pin = true;
        };

        time-tracker = {
          id = "dkdhhcbjijekmneelocdllcldcpmekmm";
          pin = true;
        };
      };

      preferences = {
        browser.show_forward_button = false;
        enable_do_not_track         = true;

        helium = {
          completed_onboarding    = true;
          global_privacy_control  = true;
          services.user_consented = true;

          browser = {
            centered_location_bar = false;
            layout                = 1;
            mru_tab_cycling       = false;
            show_avatar_button    = false;
            show_back_button      = false;
            show_reload_button    = false;
            rounded_frame         = false;
            zen_mode              = false;
          };
        };

        webkit.webprefs.fonts = {
          serif.Zyyy = "STIX Two Text";
          math.Zyyy  = "STIX Two Math";
        };
      };

      extraPolicies = {
        DnsOverHttpsMode          = "secure";
        DnsOverHttpsTemplates     = "https://dns.nextdns.io/";
        HighEfficiencyModeEnabled = false;
        ManagedBookmarks          = [ { toplevel_name = "Tools"; } ] ++ sharedBookmarks;
        NetworkPredictionOptions  = 0;
        RestoreOnStartup          = 0;
      };
    };
  };
}
