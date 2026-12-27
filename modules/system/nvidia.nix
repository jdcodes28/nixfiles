{
  flake.modules.nixos.base = { config, lib, pkgs, ... }: {
    config = lib.mkIf (config.host.gpu == "nvidia") {
      environment.variables = {
        LIBVA_DRIVER_NAME         = "nvidia";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        GBM_BACKEND               = "nvidia-drm";
        NVD_BACKEND               = "direct";
      };

      hardware = {
        graphics.extraPackages = with pkgs; [
          egl-wayland
          nvidia-vaapi-driver
        ];

        nvidia = {
          open               = true;
          modesetting.enable = true;
          nvidiaSettings     = true;
          package            = config.boot.kernelPackages.nvidiaPackages.stable;
        };
      };

      services.xserver.videoDrivers = [ "nvidia" ];
    };
  };
}
