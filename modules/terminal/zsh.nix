{ lib, ... }: {
  flake.modules = {
    generic.zsh = {
      options.noodle.terminal.zsh = {
        enable = lib.mkEnableOption "Z shell";
        setDefaultShell = lib.mkEnableOption "setting as default user shell";
      };
    };

    nixos.zsh =
      { config, ... }:
      let
        cfg = config.noodle.terminal.zsh;
      in
      {
        config = lib.mkMerge [
          (lib.mkIf cfg.enable {
            programs.zsh = {
              enable = true;
              enableBashCompletion = true;
            };
          })

          (lib.mkIf (cfg.enable && cfg.setDefaultShell) {
            users.defaultUserShell = config.programs.zsh.package;
          })
        ];
      };

    homeManager.zsh =
      { noodle, ... }:
      let
        cfg = noodle.terminal.zsh;
      in
      {
        config = lib.mkIf cfg.enable {
          programs.zsh = {
            enable = true;
            package = null;

            enableCompletion = true;
            enableVteIntegration = true;

            shellAliases = {
              "cls" = "clear";
            };

            autosuggestion = {
              enable = true;
              strategy = [
                "history"
                "completion"
              ];
            };

            syntaxHighlighting = {
              enable = true;
              highlighters = [
                "root"
                "brackets"
              ];
            };

            history = {
              size = 100;
              save = 100;

              saveNoDups = true;
              ignoreDups = true;

              extended = true;
              ignoreSpace = true;
              expireDuplicatesFirst = true;
            };
          };
        };
      };
  };
}
