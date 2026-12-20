{ lib, ... }: {
  flake.modules = {
    generic.time = {
      options.noodle.networking.time.enable = lib.mkEnableOption ''
        Enable ntpd-rs for time sync with separate sources
      '';
    };

    nixos.time =
      { config, ... }:
      let
        cfg = config.noodle.networking.time;

        mkTimeServer = mode: address: {
          inherit mode address;
        };
      in
      {
        config = lib.mkIf cfg.enable {
          services = {
            # Turn off timesyncd to prevent running two time-sync daemons
            timesyncd.enable = lib.mkForce false;

            ntpd-rs = {
              enable = true;
              useNetworkingTimeServers = false;

              settings = {
                synchronization.minimum-agreeing-sources = 3;

                source =
                  [
                    # Netnod - Stockholm & Malmo
                    "sth1.nts.netnod.se"
                    "sth2.nts.netnod.se"

                    "mmo1.nts.netnod.se"
                    "mmo2.nts.netnod.se"

                    # TimeNL - Arnhem & Ede
                    "ntppool1.time.nl"
                    "ntppool2.time.nl"

                    # System76 - Ohio & Oregon
                    "ohio.time.system76.com"
                    "oregon.time.system76.com"
                  ]
                  |> map (mkTimeServer "nts");
              };
            };
          };

          systemd.services.ntpd-rs = {
            # NOTE: fix ntpd-rs gating `graphical.target` when booting
            after = lib.mkForce [ "network.target" ];
            wants = lib.mkForce [ "network.target" ];

            # NOTE: Remove unneeded capabilities for client only function
            serviceConfig = {
              AmbientCapabilities = lib.mkForce [ "CAP_SYS_TIME" ];
              CapabilityBoundingSet = lib.mkForce [ "CAP_SYS_TIME" ];
            };
          };
        };
      };
  };
}
