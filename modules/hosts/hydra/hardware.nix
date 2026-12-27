{
  configurations.nixos.hydra.module = { config, lib, modulesPath, ... }: {
    imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

    boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "nvme" "usbhid" "usb_storage" "sd_mod" ];
    boot.initrd.kernelModules = [ ];
    boot.kernelModules = [ "kvm-amd" ];
    boot.extraModulePackages = [ ];

    fileSystems."/" =
      { device = "/dev/mapper/luks-531371b7-b7c3-42f3-8f49-6a9e80594f3c";
        fsType = "btrfs";
      };

    boot.initrd.luks.devices."luks-531371b7-b7c3-42f3-8f49-6a9e80594f3c".device = "/dev/disk/by-uuid/531371b7-b7c3-42f3-8f49-6a9e80594f3c";

    fileSystems."/home" =
      { device = "/dev/mapper/luks-531371b7-b7c3-42f3-8f49-6a9e80594f3c";
        fsType = "btrfs";
        options = [ "subvol=home" ];
      };

    fileSystems."/nix" =
      { device = "/dev/mapper/luks-531371b7-b7c3-42f3-8f49-6a9e80594f3c";
        fsType = "btrfs";
        options = [ "subvol=nix" ];
      };

    fileSystems."/boot" =
      { device = "/dev/disk/by-uuid/AF92-E3A3";
        fsType = "vfat";
        options = [ "fmask=0077" "dmask=0077" ];
      };

    swapDevices = [ ];

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
