{ lib, ... }: {
  flake.modules = {
    generic.greetd = {
      options.noodle.desktop.greetd.enable = lib.mkEnableOption ''
        Enable greetd login greeter with tuigreet
      '';
    };

    nixos.greetd =
      { config, pkgs, ... }:
      let
        cfg = config.noodle.desktop;
      in
      {
        config = lib.mkIf cfg.greetd.enable {
          services.greetd =
            let
              command = if cfg.uwsm.enable then "uwsm start default" else "";
            in
            {
              enable = true;
              useTextGreeter = true;

              settings.default_session.command = "${lib.getExe pkgs.tuigreet} --remember --cmd '${command}' ";
            };
        };
      };
  };
}
