{ lib, ... }: {
  flake.modules = {
    generic.console = {
      options.noodle.terminal.console = {
        customFont = lib.mkEnableOption "VT custom terminal font";
        enableTheming = lib.mkEnableOption "use of centrally managed theme";
      };
    };

    nixos.console =
      { config, pkgs, ... }:
      let
        cfg = config.noodle.terminal.console;
      in
      {
        config = lib.mkMerge [
          (lib.mkIf cfg.customFont {
            console = {
              earlySetup = true;

              packages = [ pkgs.cozette ];
              font = "${pkgs.cozette}/share/consolefonts/cozette12x26.psfu";
            };
          })

          (lib.mkIf cfg.enableTheming {
            # TODO: Switch colors to a config wide theming template and module
            console.colors = [
              # Normal colors
              "080808"
              "D70000"
              "789978"
              "FFAA88"
              "7788AA"
              "D7007D"
              "708090"
              "DEEEED"

              # Bright colors
              "444444"
              "D70000"
              "789978"
              "FFAA88"
              "7788AA"
              "D7007D"
              "708090"
              "DEEEED"
            ];
          })
        ];
      };
  };
}
