{ lib, ... }: {
  flake.modules.generic.dns = {
    options.noodle.networking.dns = {
      enable = lib.mkEnableOption ''
        Enable custom DNS settings separate from the gateway provided options
        defaulting to using quad9 dns
      '';

      unbound = {
        enable = lib.mkEnableOption ''
          Enable custom unbound recursive dns settings
        '';

        useBlocklists = lib.mkEnableOption ''
          Enable a list of pre-selected ad/malware/site blocklists
        '';
      };
    };
  };

  flake.modules.nixos.dns =
    { config, ... }:
    let
      cfg = config.noodle.networking.dns;
    in
    {
      config = lib.mkMerge [
        (lib.mkIf cfg.enable {
          networking.nameservers = lib.mkAfter [
            # Quad9 default DNS
            "9.9.9.9"
            "149.112.112.112"
          ];
        })

        (lib.mkIf (cfg.enable && cfg.unbound.enable) {
          networking.nameservers = [ "127.0.0.1:5335" ];

          containers.unbound = {
            autoStart = true;
            restartIfChanged = true;

            privateUsers = "pick";
            privateNetwork = true;

            forwardPorts = [
              {
                containerPort = 5335;
                hostPort = 5335;
                protocol = "udp";
              }
              {
                containerPort = 5335;
                hostPort = 5335;
                protocol = "tcp";
              }
            ];

            config = {
              services.unbound = {
                enable = true;
                enableRootTrustAnchor = true;
                resolveLocalQueries = false;

                settings = lib.mkMerge [
                  {
                    server = {
                      # Log settings
                      verbosity = 1;

                      # Interface settings
                      interface = "127.0.0.1";
                      port = 5335;

                      do-udp = true;
                      do-tcp = true;
                      do-ip4 = true;
                      do-ip6 = false;

                      prefer-ip4 = true;

                      do-not-query-address = "::/0";

                      # Access settings
                      access-control = [
                        "192.168.0.0/16 allow"
                      ];

                      private-address = [
                        # Local IP ranges
                        "192.168.0.0/16"
                        "168.254.0.0/16"
                        "172.16.0.0/12"
                        "10.0.0.0/8"
                        "fd00::/8"
                        "fe80::/10"

                        # non-public IP ranges
                        "192.0.2.0/24"
                        "198.51.100.0/24"
                        "203.0.113.0/24"
                        "255.255.255.255/24"
                        "2001:db8::/32"
                      ];

                      # Privacy settings
                      aggressive-nsec = true;
                      qname-minimisation = true;

                      # TODO: Review effectiveness and usage
                      # qname-minimisation-strict = true;

                      hide-version = true;
                      hide-identity = true;
                      hide-http-user-agent = true;
                      hide-trustanchor = true;

                      # Hardening settings
                      harden-glue = true;
                      harden-unverified-glue = true;

                      harden-short-bufsize = true;
                      harden-dnssec-stripped = true;
                      harden-below-nxdomain = true;

                      harden-algo-downgrade = true;
                      harden-unknown-additional = true;
                      harden-referral-path = true;

                      # TODO: Review effectiveness and usage
                      # use-caps-for-id = true;

                      # Cache settings
                      cache-min-ttl = 60;
                      cache-max-ttl = 43200; # 12 Hours

                      # Performance settings
                      edns-buffer-size = 1232;

                      prefetch = true;

                      so-rcvbuf = "1m";

                      # Resource settings
                      num-threads = 1;
                    };

                    remote-control = {
                      control-enable = lib.mkForce false;
                    };
                  }
                  (lib.mkIf cfg.unbound.useBlocklists {
                    server = {
                      module-config = ''"respip validator iterator"'';
                    };

                    rpz = [
                      {
                        name = "hagezi.ultimate.rpz.";
                        url = "https://hagezi-mirror.dnsbunker.org/rpz/ultimate.txt";
                      }
                      {
                        name = "hagezi.tif-1.rpz.";
                        url = "https://hagezi-mirror.dnsbunker.org/rpz/tif-1.txt";
                      }
                      {
                        name = "hagezi.tif-2.rpz.";
                        url = "https://hagezi-mirror.dnsbunker.org/rpz/tif-2.txt";
                      }
                      {
                        name = "hagezi.anti-piracy.rpz.";
                        url = "https://hagezi-mirror.dnsbunker.org/rpz/anti.piracy.txt";
                      }
                      {
                        name = "hagezi.nsfw.rpz.";
                        url = "https://hagezi-mirror.dnsbunker.org/rpz/nsfw.txt";
                      }
                      {
                        name = "hagezi.gambling.rpz.";
                        url = "https://hagezi-mirror.dnsbunker.org/rpz/gambling.txt";
                      }
                    ];
                  })
                ];
              };
            };
          };
        })
      ];
    };
}
