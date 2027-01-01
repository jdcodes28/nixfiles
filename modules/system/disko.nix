{ inputs, lib, ... }: {
  flake.modules.nixos.base = { config, ... }:
    let
      cfg = config.host.disk;
    in
    {
      imports = [ inputs.disko.nixosModules.disko ];

      config = lib.mkIf (cfg.device != null) {
        disko.devices.disk.${config.networking.hostName} = {
          type   = "disk";
          device = cfg.device;

          content = {
            type = "gpt";
            partitions = {
              ESP = {
                size = cfg.espSize;
                type = "EF00";
                content = {
                  type         = "filesystem";
                  format       = "vfat";
                  mountpoint   = "/boot";
                  mountOptions = [ "fmask=0077" "dmask=0077" ];
                };
              };

              luks = {
                size = "100%";
                content = {
                  type            = "luks";
                  name            = "cryptroot";
                  askPassword     = true;
                  extraFormatArgs = [ "--type" "luks2" ];

                  settings = {
                    allowDiscards    = true;
                    bypassWorkqueues = cfg.luksBypassWorkqueues;
                  };

                  content = {
                    type      = "btrfs";
                    extraArgs = [ "-f" ];

                    subvolumes = {
                      "root" = {
                        mountpoint   = "/";
                        mountOptions = [ "compress=zstd" "noatime" ];
                      };

                      "home" = {
                        mountpoint   = "/home";
                        mountOptions = [ "compress=zstd" "noatime" ];
                      };

                      "nix" = {
                        mountpoint   = "/nix";
                        mountOptions = [ "compress=zstd" "noatime" ];
                      };
                    } // lib.optionalAttrs (cfg.swapSize != null) {
                      "swap" = {
                        mountpoint         = "/.swapvol";
                        swap.swapfile.size = cfg.swapSize;
                      };
                    };
                  };
                };
              };
            };
          };
        };
      };
    };
}
