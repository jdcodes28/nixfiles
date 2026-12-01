{
  pkgs,
  ...
}: {
  boot = {
    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
    loader.efi.canTouchEfiVariables = true;
  };

  hardware.bluetooth.enable = true;

  services = {
    mullvad-vpn.enable = true;
    upower.enable = true;
  };

  time.timeZone = "America/Chicago";

  system.stateVersion = "26.11";

  imports = [ ./limine.nix ];
}
