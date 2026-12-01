{ lib, self, ... }: {
  flake.modules = {
    generic.noctalia = {
      options.noodle.desktop.noctalia.enable = lib.mkEnableOption ''
        Enable Noctalia wayland userland shell
      '';
    };

    nixos.noctalia =
      { config, ... }:
      let
        cfg = config.noodle.desktop.noctalia;
      in
      {
        config = lib.mkIf cfg.enable {
          noodle.desktop.hyprland = {
            binds =
              let
                ipc = "noctalia msg";
              in
              [
                # Shell controls
                {
                  keybind = "grave";
                  command = "hl.dsp.exec_cmd('${ipc} panel-toggle launcher')";
                }
                {
                  keybind = "tab";
                  command = "hl.dsp.exec_cmd('${ipc} panel-toggle control-center')";
                }
                {
                  keybind = "semicolon";
                  command = "hl.dsp.exec_cmd('${ipc} settings-toggle')";
                }

                # Window controls
                {
                  keybind = "alt + tab";
                  command = "hl.dsp.exec_cmd('${ipc} window-switcher hold')";
                  useMod = false;
                }
                {
                  keybind = "alt + shift + tab";
                  command = "hl.dsp.exec_cmd('${ipc} window-switcher hold reverse')";
                  useMod = false;
                }

                # Screenshot controls
                {
                  keybind = "print";
                  command = "hl.dsp.exec_cmd('${ipc} screenshot-region')";
                  useMod = false;
                }
                {
                  keybind = "ctrl + print";
                  command = "hl.dsp.exec_cmd('${ipc} screenshot-window')";
                  useMod = false;
                }
                {
                  keybind = "shift + print";
                  command = "hl.dsp.exec_cmd('${ipc} screenshot-fullscreen')";
                  useMod = false;
                }

                # Media contorls
                {
                  keybind = "XF86AudioRaiseVolume";
                  command = "hl.dsp.exec_cmd('${ipc} volume-up')";
                  useMod = false;
                }
                {
                  keybind = "XF86AudioLowerVolume";
                  command = "hl.dsp.exec_cmd('${ipc} volume-down')";
                  useMod = false;
                }
                {
                  keybind = "XF86AudioMute";
                  command = "hl.dsp.exec_cmd('${ipc} volume-mute')";
                  useMod = false;
                }
              ];

            windowRules = [
              {
                match.class = "dev.noctalia.Noctalia";
                float = true;
                size = "monitor_w*0.5625 monitor_h*0.85";
              }
            ];

            workspaceRules =
              5
              |> builtins.genList (
                i:
                let
                  ws = toString (i + 1);
                in
                {
                  workspace = "${ws}";
                  persistent = true;
                }
              );

            layerRules = [
              {
                name = "noctalia-no-anim";
                match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
                no_anim = true;
              }
            ];
          };
        };
      };

    homeManager.noctalia =
      { noodle, ... }:
      let
        cfg = noodle.desktop.noctalia;
      in
      {
        config = lib.mkIf cfg.enable {
          programs.noctalia = {
            enable = true;
            systemd.enable = true;

            settings = {
              theme = {
                mode = "dark";
                shell_mode = "follow";

                source = "wallpaper";
                wallpaper_scheme = "m3-monochrome";
              };

              shell = {
                setup_wizard_enabled = false;

                font_family = "SpaceMono Nerd Font Mono";

                # NOTE: Preferred native method over launch_apps_custom_command
                #       and achieves the same effect of `uwsm app -- $CMD`
                launch_apps_as_systemd_services = true;

                clipboard_enabled = false;
                clipboard_keep_from_closed_app = false;
                clipboard_history_max_entries = 1;

                panel = {
                  transparency_mode = "glass";
                };

                launcher = {
                  layout = "simple";
                  categories = false;

                  width = 480;

                  compact = true;
                  app_grid = true;
                };

                screenshot = {
                  save_to_file = true;
                  copy_to_clipboard = true;

                  format = "jxl";
                  quality = 100;

                  annotate = false;

                  # TODO: Re-visit when rust-based clipboard is found and installed
                  pipe_command = "";
                  pipe_to_command = false;
                };
              };

              bar.default = {
                position = "left";

                radius = 50;

                concave_edge_corners = false;

                margin_edge = 10;

                widget_spacing = 10;
              };

              wallpaper = {
                enabled = true;
                fill_mode = "crop";

                transition_on_startup = true;

                directory = "${self}/assets/wallpapers";

                automation = {
                  enabled = true;
                  interval_seconds = 3600;
                  pause_on_fullscreen = true;
                };
              };

              nightlight = {
                enabled = true;

                temperature_day = 5500;
                temperature_night = 3000;
              };

              weather = {
                enabled = true;
                refresh_minutes = 15;
                unit = "imperial";
                effects = true;
              };
            };
          };
        };
      };
  };
}
