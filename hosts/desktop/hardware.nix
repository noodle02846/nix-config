{ lib, ... }: {
  # Automatically generated hardware configuration:
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/70f94fce-53bf-43b5-9ccf-f5159d4258c8";
      fsType = "ext4";
    };

    "/boot" = {
      device = "/dev/disk/by-uuid/355E-34CC";
      fsType = "vfat";

      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
