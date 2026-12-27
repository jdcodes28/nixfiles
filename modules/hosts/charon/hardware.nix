{
  configurations.nixos.charon.module = { config, lib, modulesPath, ... }: {
    imports =
      [ (modulesPath + "/installer/scan/not-detected.nix")
      ];

    boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usb_storage" "sd_mod" "rtsx_pci_sdmmc" ];
    boot.initrd.kernelModules = [ ];
    boot.kernelModules = [ "kvm-amd" ];
    boot.extraModulePackages = [ ];

    fileSystems."/" =
      { device = "/dev/mapper/luks-7a23e9db-644a-4dce-a8b0-104e23a2eb9b";
        fsType = "btrfs";
      };

    boot.initrd.luks.devices."luks-7a23e9db-644a-4dce-a8b0-104e23a2eb9b".device = "/dev/disk/by-uuid/7a23e9db-644a-4dce-a8b0-104e23a2eb9b";
    boot.initrd.luks.devices."luks-1b5115c6-ed81-47dd-a26a-eab147b3c00a".device = "/dev/disk/by-uuid/1b5115c6-ed81-47dd-a26a-eab147b3c00a";

    fileSystems."/home" =
      { device = "/dev/mapper/luks-7a23e9db-644a-4dce-a8b0-104e23a2eb9b";
        fsType = "btrfs";
        options = [ "subvol=home" ];
      };

    fileSystems."/nix" =
      { device = "/dev/mapper/luks-7a23e9db-644a-4dce-a8b0-104e23a2eb9b";
        fsType = "btrfs";
        options = [ "subvol=nix" ];
      };

    fileSystems."/boot" =
      { device = "/dev/disk/by-uuid/FB83-36A4";
        fsType = "vfat";
        options = [ "fmask=0077" "dmask=0077" ];
      };

    swapDevices =
      [ { device = "/dev/mapper/luks-1b5115c6-ed81-47dd-a26a-eab147b3c00a"; }
      ];

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
