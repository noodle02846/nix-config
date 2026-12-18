{ lib, ... }: {
  flake.modules = {
    generic.starship = {
      options.noodle.terminal.starship.enable = lib.mkEnableOption ''
        Starship prompt
      '';
    };

    homeManager.starship =
      { noodle, ... }:
      let
        cfg = noodle.terminal.starship;
      in
      {
        config = lib.mkIf cfg.enable {
          programs.starship = {
            enable = true;
            enableZshIntegration = true;
          };
        };
      };
  };
}
