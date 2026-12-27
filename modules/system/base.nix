{ config, ... }:
let
  user = config.username;
in
{
  flake.modules.nixos.base = {
    i18n.defaultLocale = "en_US.UTF-8";
    time.timeZone      = "America/Chicago";

    networking.networkmanager.enable = true;
    users.users.${user}.extraGroups  = [ "networkmanager" ];

    services = {
      fstrim.enable  = true;
      kmscon.enable  = true;
    };

    security = {
      polkit.enable  = true;
      sudo-rs.enable = true;
    };
  };
}
