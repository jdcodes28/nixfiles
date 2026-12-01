{
  config,
  pkgs,
  ...
}: {
  boot = {
    initrd.luks.devices = {
      "luks-7a39d4c0-cd64-462d-90b3-d1a683467e57".bypassWorkqueues = true;
      "luks-bf0876fc-2e6a-4e1e-8b48-1ecb5eda75a5".bypassWorkqueues = true;
    };

    kernel.sysctl = {
      "vm.dirty_bytes"            = 268435456;
      "vm.dirty_background_bytes" = 67108864;
    };

    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
    loader.efi.canTouchEfiVariables = true;
  };

  environment.variables = {
    LIBVA_DRIVER_NAME         = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    GBM_BACKEND               = "nvidia-drm";
    NVD_BACKEND               = "direct";
  };

  hardware = {
    graphics = {
      extraPackages = with pkgs; [
        egl-wayland
        nvidia-vaapi-driver
      ];
    };

    nvidia = {
      open = true;
      modesetting.enable = true;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  time.timeZone = "America/Chicago";

  system.stateVersion = "26.11";

  imports = [ ./limine.nix ];
}
