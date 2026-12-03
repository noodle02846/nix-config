{ lib, ... }: {
  flake.modules = {
    generic.cursor = { pkgs, ... }: {
      options.noodle.desktop.cursor = {
        enable = lib.mkEnableOption ''
          Enable global desktop cursor settings
        '';

        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.bibata-cursors;
        };

        name = lib.mkOption {
          type = lib.types.str;
          default = "Bibata-Modern-Ice";
        };

        size = lib.mkOption {
          type = lib.types.number;
          default = 24;
        };
      };
    };

    homeManager.cursor =
      { noodle, ... }:
      let
        cfg = noodle.desktop.cursor;
      in
      {
        config = lib.mkIf cfg.enable {
          home.pointerCursor = {
            enable = true;

            inherit (cfg) package name size;
          };
        };
      };
  };
}
