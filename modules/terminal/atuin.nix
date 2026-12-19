{ lib, ... }: {
  flake.modules = {
    generic.atuin = {
      options.noodle.terminal.atuin = {
        enable = lib.mkEnableOption "Atuin";
        enableMCPIntegration = lib.mkEnableOption "Atuin MCP local server";
      };
    };

    homeManager.atuin =
      { noodle, config, ... }:
      let
        cfg = noodle.terminal.atuin;
      in
      {
        config = lib.mkMerge [
          (lib.mkIf cfg.enable {
            programs.atuin = {
              enable = true;

              enableZshIntegration = true;
              forceOverwriteSettings = true;

              daemon = {
                enable = true;
                logLevel = "warn";
              };

              settings = {
                update_check = false;
                show_whats_new = true;

                # Syncing
                # NOTE: Disabled until self-hosted atuin service is setup
                auto_sync = false;
                sync_address = "https://does.not-yet.exist";

                sync.mode = "off";

                threads = {
                  enabled = true;

                  # Disables capturing tool outputs & inputs
                  capture_tools = false;
                };
              };
            };
          })

          (lib.mkIf (cfg.enable && cfg.enableMCPIntegration) {
            programs.mcp.servers.atuin = {
              command = lib.getExe config.programs.atuin.package;
              args = [ "mcp" ];
            };
          })
        ];
      };
  };
}
