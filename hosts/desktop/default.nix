_: {
  imports = [
    ./sops.nix
    ./boot.nix
    ./users.nix
    ./systemd.nix
    ./hardware.nix
    ./security.nix
    ./networking.nix
    ./environment.nix

    # ../../modules/nixos/desktop/uwsm.nix
    # ../../modules/nixos/desktop/hyprland.nix

    # ../../modules/nixos/programs/zsh.nix
    ../../modules/nixos/programs/steam.nix

    # ../../modules/nixos/services/ntpd.nix
    # ../../modules/nixos/services/greetd.nix
    # ../../modules/nixos/services/mullvad.nix
    # ../../modules/nixos/services/pipewire.nix
  ];

  noodle = {
    hardware = {
      firmware.enableRedistribution = true;

      intel.updateMicrocode = true;

      nvidia.enable = true;

      corsair = {
        enable = true;
        group = 100; # TODO: Switch to specifically declared ckb-next daemon gorup
      };
    };

    system = {
      swap.enable = true;
    };

    networking = {
      dns.enable = true;
      time.enable = true;

      network = {
        enable = true;
        interface = "eno1";
        macType = "device";
      };

      mullvad = {
        enable = true;
        daemon.enableHardening = true;
      };
    };

    audio = {
      useRealtimeKit = true;
      pipewire.enable = true;
    };

    desktop = {
      uwsm = {
        enable = true;
        reducePackageSet = true;
      };

      greetd.enable = true;

      hyprland = {
        enable = true;
        setWaylandVariables = true;

        monitors = [
          {
            output = "DP-1";
            mode = "1920x1080@144";
            position = "0x0";
            scale = "1";
          }
        ];
      };

      cursor.enable = true;

      noctalia.enable = true;
    };

    terminal = {
      console = {
        customFont = true;
        enableTheming = true;
      };

      foot.enable = true;

      zsh = {
        enable = true;
        setDefaultShell = true;
      };

      starship.enable = true;

      atuin = {
        enable = true;
        enableMCPIntegration = true;
      };
    };
  };

  time.timeZone = "America/Chicago";

  # NOTE: Disables acpid service enabled by NVIDIA x11 videoDrivers
  services.acpid.enable = false;

  # NOTE: Disables TTS speech services
  services.speechd.enable = false;

  nix = {
    gc = {
      automatic = true;
      persistent = true;

      options = "--delete-older-than 7d";

      dates = [ "04:00" ];
      randomizedDelaySec = "30min";
    };

    optimise = {
      automatic = true;
      persistent = true;

      dates = [ "04:30" ];
      randomizedDelaySec = "30min";
    };

    settings = {
      # Replace default "*", allowing all users
      allowed-users = [
        "user"
        "svc"
      ];

      trusted-users = [ "root" ];

      # Enable flakes + flakes specific nix commands (e.g. nix develop)
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operators"
      ];
    };
  };

  # HACK: Move declaration to system module to bypass `useGlobalPkgs`
  nixpkgs.config.allowUnfreePackages = [
    "discord"
    "discord-unwrapped"
  ];

  system.stateVersion = "26.05";
}
