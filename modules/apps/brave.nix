{ ... }: {
  flake.modules.nixos.desktop = { config, lib, pkgs, ... }:
  let
    nvidia = config.host.gpu == "nvidia";

    sharedBookmarks = import ../../lib/bookmarks.nix {
      mkFolder   = name: children: { inherit name children; };
      mkBookmark = name: url: { inherit name url; };
    };

    base = pkgs.brave-origin.override {
      commandLineArgs = lib.concatStringsSep " " (
        [
          "--ozone-platform=wayland"
        ]
        ++ lib.optionals nvidia [
          "--enable-features=WaylandWindowDecorations,AcceleratedVideoDecodeLinuxGL,AcceleratedVideoEncoder,VaapiOnNvidiaGPUs"
        ]
      );
    };

    bravePkg =
      if nvidia then
        base.overrideAttrs (old: {
          preFixup = (old.preFixup or "") + ''
            gappsWrapperArgs+=(--set NVD_SINGLE_BUFFER 1)
          '';
        })
      else
        base;
  in
  {
    programs.brave = {
      enable  = true;
      package = bravePkg;

      policies = {
        BraveGlobalPrivacyControlEnabled = true;
        DnsOverHttpsMode                 = "secure";
        DnsOverHttpsTemplates            = "https://dns.nextdns.io/";
        HighEfficiencyModeEnabled        = false;
        ManagedBookmarks                 = [ { toplevel_name = "Tools"; } ] ++ sharedBookmarks;
        NetworkPredictionOptions         = 0;
        RestoreOnStartup                 = 5;
      };
    };
  };
}
