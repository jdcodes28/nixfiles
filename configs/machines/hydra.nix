{
  config,
  pkgs,
  ...
}: {
  boot = {
    initrd.luks.devices = {
      "luks-531371b7-b7c3-42f3-8f49-6a9e80594f3c".bypassWorkqueues = true;
    };

    kernelParams = [ "systemd.tpm2_wait=false" ];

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
