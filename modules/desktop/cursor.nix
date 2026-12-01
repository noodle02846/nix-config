{ lib, ... }: {
  flake.modules.homeManager.cursor = { noodle, pkgs, ... }: {
    config = lib.mkIf noodle.desktop.noctalia.enable {
      home.pointerCursor = {
        enable = true;
        package = pkgs.bibata-cursors;

        name = "Bibata-Modern-Ice";
        size = 24;
      };
    };
  };
}
