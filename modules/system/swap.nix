{ lib, ... }: {
  flake.modules = {
    generic.swap = {
      options.noodle.system.swap.enable = lib.mkEnableOption "swap settings";
    };

    nixos.swap =
      { config, ... }:
      let
        cfg = config.noodle.system.swap;
      in
      {
        config = lib.mkIf cfg.enable {
          boot = {
            kernel.sysctl = {
              # Recommended zram swap settings
              "vm.swappiness" = 200; # Raised from 180 to 200
              "vm.page-cluster" = 0;
              "vm.watermark_boost_factor" = 0;
              "vm.watermark_scale_factor" = 125;
            };

            kernelModules = [ "zram" ];
          };

          zramSwap = {
            enable = true;
            priority = 10;
            memoryPercent = 50;
          };
        };
      };
  };
}
