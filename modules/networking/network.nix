{ lib, ... }: {
  flake.modules = {
    generic.network = {
      options.noodle.networking.network = {
        enable = lib.mkEnableOption "systemd-networkd network management";

        interface = lib.mkOption {
          type = lib.types.str;
          default = "eno1";
          description = "Main network interface";
        };

        macType = lib.mkOption {
          type = lib.types.enum [
            "device"
            "stable"
          ];
          default = "device";
          description = "MAC identifier type to select and use";
        };
      };
    };

    nixos.network =
      { config, ... }:
      let
        cfg = config.noodle.networking.network;
      in
      {
        config = lib.mkIf cfg.enable {
          systemd.network = {
            enable = true;

            networks."10-wan" = {
              matchConfig.Name = cfg.interface;

              DHCP = "ipv4";
              dhcpV4Config = {
                UseDNS = false;
                UseNTP = false;
                UseSIP = false;

                UseHostname = false;
                SendHostname = true;

                ClientIdentifier = if cfg.macType == "device" then "mac" else "duid";
              };

              linkConfig = {
                RequiredForOnline = "routable";
                RequiredFamilyForOnline = "ipv4";
              };
            };
          };

          # Preloade kernel modules
          boot.kernelModules = [
            "af_packet"
          ];

          networking = {
            # Disable dhcpcd
            useDHCP = lib.mkForce false;
            dhcpcd.enable = lib.mkForce false;

            networkmanager.enable = lib.mkForce false;
          };
        };
      };
  };
}
