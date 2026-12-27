{
  flake.modules.homeManager.desktop = { lib, osConfig, pkgs, ... }:
  let
    nvidia = osConfig.host.gpu == "nvidia";
  in
  {
    programs.obs-studio = {
      enable = true;

      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-vkcapture
      ] ++ lib.optionals (!nvidia) [ obs-vaapi ];
    };
  };
}
