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

                mkIPCBind = keybind: subCommand: useMod: {
                  inherit keybind useMod;
                  command = "hl.dsp.exec_cmd('${ipc} ${subCommand}')";
                };
              in
              [
                # Shell controls
                (mkIPCBind "grave" "panel-toggle launcher" true)
                (mkIPCBind "tab" "panel-toggle control-center" true)
                (mkIPCBind "semicolon" "settings-toggle" true)

                # Window controls
                (mkIPCBind "alt + tab" "window-switcher hold" false)
                (mkIPCBind "alt + shift + tab" "window-switcher hold reverse" false)

                # Screenshot controls
                (mkIPCBind "print" "screenshot-region" false)
                (mkIPCBind "ctrl + print" "screenshot-window" false)
                (mkIPCBind "shift + print" "screenshot-fullscreen" false)

                # Media controls
                (mkIPCBind "XF86AudioRaiseVolume" "volume-up" false)
                (mkIPCBind "XF86AudioLowerVolume" "volume-down" false)
                (mkIPCBind "XF86AudioMute" "volume-mute" false)

                (mkIPCBind "XF86AudioPlay" "media toggle" false)
                (mkIPCBind "XF86AudioStop" "media stop" false)
                (mkIPCBind "XF86AudioPrev" "media previous" false)
                (mkIPCBind "XF86AudioNext" "media next" false)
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
              {
                name = "noctalia-blur";
                match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
                ignore_alpha = 0.5;
                blur = true;
                blur_popups = true;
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

                # Clipboard settings
                # NOTE: Does not affect screenshot clipboard settings
                clipboard_enabled = false;
                clipboard_keep_from_closed_apps = false;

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

                background_opacity = 0.75;

                radius = 50;

                concave_edge_corners = false;

                margin_edge = 10;

                widget_spacing = 10;

                start = [
                  "launcher"
                  "control-center"
                  "wallpaper"
                  "workspaces"
                ];
                center = [ "clock" ];
                end = [
                  "tray"
                  "media"
                  "privacy"
                  "notifications"
                  "volume"
                  "session"
                ];
              };

              widget.privacy.hide_inactive = true;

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
