{
  config,
  lib,
  pkgs,
  ...
}:
let
  hasNvidia = builtins.elem "nvidia" config.services.xserver.videoDrivers;

  sharedBookmarks = import ../lib/bookmarks.nix {
    mkFolder = name: children: { inherit name children; };
    mkBookmark = name: url: { inherit name url; };
  };

  base = pkgs.brave.override {
    commandLineArgs = lib.concatStringsSep " " (
      [
        "--ozone-platform=wayland"
      ]
      ++ lib.optionals hasNvidia [
        "--enable-features=WaylandWindowDecorations,AcceleratedVideoDecodeLinuxGL,AcceleratedVideoEncoder,VaapiOnNvidiaGPUs"
      ]
    );
  };

  bravePkg =
    if hasNvidia then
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
    enable = true;
    package = bravePkg;

    policies = {
      BraveGlobalPrivacyControlEnabled = true;
      DnsOverHttpsMode = "secure";
      DnsOverHttpsTemplates = "https://dns.nextdns.io/";
      HighEfficiencyModeEnabled = false;
      ManagedBookmarks = [ { toplevel_name = "Tools"; } ] ++ sharedBookmarks;
      NetworkPredictionOptions = 0;
      RestoreOnStartup = 5;
    };
  };
}
