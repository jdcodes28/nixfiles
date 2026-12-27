{ config, ... }:
let
  user = config.username;
in
{
  flake.modules.nixos.base.services.syncthing = {
    enable           = true;
    openDefaultPorts = true;
    inherit user;
    dataDir          = "/home/${user}";
    configDir        = "/home/${user}/.local/state/syncthing";
  };
}
