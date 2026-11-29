{ lib, ... }: {
  flake.modules = {
    generic.uwsm = {
      options.noodle.desktop.uwsm = {
        enable = lib.mkEnableOption ''
          Enable UWSM wayland session manager
        '';
        reducePackageSet = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = ''
            Reduce unused programs, packages, and potential command attack surface
          '';
        };
      };
    };

    nixos.uwsm =
      { config, pkgs, ... }:
      let
        cfg = config.noodle.desktop.uwsm;
      in
      {
        config = lib.mkIf cfg.enable {
          programs.uwsm = {
            enable = true;
            package =
              if cfg.reducePackageSet then
                pkgs.uwsm.override {
                  fumonSupport = false;
                  uuctlSupport = false;
                  uwsmAppSupport = false;
                }
              else
                pkgs.uwsm;
          };
        };
      };

  };
}
