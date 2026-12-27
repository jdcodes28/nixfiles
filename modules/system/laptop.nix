{
  flake.modules.nixos.base = { config, lib, ... }: {
    config = lib.mkIf (config.host.formFactor == "laptop") {
      hardware.bluetooth.enable = true;
      services.upower.enable    = true;
    };
  };
}
