{ lib, ... }: {
  flake.modules = {
    generic.hyprland = {
      options.noodle.desktop.hyprland = {
        enable = lib.mkEnableOption ''
          Enable Hyprland wayland compositor
        '';

        monitors = lib.mkOption {
          type = lib.types.listOf (
            lib.types.submodule {
              freeformType = lib.types.attrs;

              options = {
                output = lib.mkOption {
                  type = lib.types.str;
                  description = ''
                    Monitor output name
                  '';
                };

                mode = lib.mkOption {
                  type = lib.types.str;
                  description = ''
                    Resolution and refresh rate merged with @
                  '';
                };

                position = lib.mkOption {
                  type = lib.types.str;
                  default = "0x0";
                  description = ''
                    Position of monitor output scaled from resolution
                  '';
                };

                scale = lib.mkOption {
                  type = lib.types.str;
                  default = "1";
                  description = ''
                    Monitor output resolution scale factor
                  '';
                };
              };
            }
          );
        };

        binds = lib.mkOption {
          type = lib.types.listOf (
            lib.types.submodule {
              options = {
                keybind = lib.mkOption {
                  type = lib.types.str;
                  description = ''
                    Keycode to use and bind, https://wiki.hypr.land/configuring/core/binds/#uncommon-syms--binding-with-a-keycode
                  '';
                };

                command = lib.mkOption {
                  type = lib.types.str;
                  description = ''
                    Lua code that gets executed and ran
                  '';
                };

                mouseOnly = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = ''
                    Bind only the mouse or mouse button
                  '';
                };

                useMod = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = ''
                    Prefix with default mod variable
                  '';
                };
              };
            }
          );

          default = [
            {
              keybind = "Escape";
              command = "hl.dsp.window.close()";
            }
            {
              keybind = "M";
              command = "hl.dsp.exit()";
            }
            {
              keybind = "mouse:272";
              command = "hl.dsp.window.drag()";
              mouseOnly = true;
            }
            {
              keybind = "mouse:273";
              command = "hl.dsp.window.resize()";
              mouseOnly = true;
            }
            {
              keybind = "equal";
              command = "hl.dsp.focus({ workspace = 'e+1' })";
            }
            {
              keybind = "minus";
              command = "hl.dsp.focus({ workspace = 'e-1' })";
            }
          ]
          ++ (
            9
            |> builtins.genList (
              i:
              let
                ws = toString (i + 1);
              in
              [
                {
                  keybind = "${ws}";
                  command = "hl.dsp.focus({ workspace = ${ws} })";
                }
                {
                  keybind = "SHIFT + ${ws}";
                  command = "hl.dsp.window.move({ workspace = ${ws} })";
                }
              ]
            )
            |> builtins.concatLists
          );
        };

        curve = lib.mkOption {
          type = lib.types.listOf (
            lib.types.submodule {
              options = {
                name = lib.mkOption {
                  type = lib.types.str;
                  description = ''
                    Curve bezier/spring name, used in `hl.animation`
                  '';
                };

                type = lib.mkOption {
                  type = lib.types.enum [
                    "bezier"
                    "spring"
                  ];
                  description = ''
                    Curve type
                  '';
                };

                points = lib.mkOption {
                  type = lib.types.listOf (lib.types.listOf lib.types.number);
                  default = [ ];
                  description = ''
                    List of points used in bezier curves
                  '';
                };

                mass = lib.mkOption {
                  type = lib.types.nullOr lib.types.number;
                  default = null;
                  description = "";
                };

                stiffness = lib.mkOption {
                  type = lib.types.nullOr lib.types.number;
                  default = null;
                  description = "";
                };

                damping = lib.mkOption {
                  type = lib.types.nullOr lib.types.number;
                  default = null;
                  description = "";
                };
              };
            }
          );

          default = [
            {
              name = "easeOutQuint";
              type = "bezier";
              points = [
                [
                  0.23
                  1
                ]
                [
                  0.32
                  1
                ]
              ];
            }
            {
              name = "easeInOutCubic";
              type = "bezier";
              points = [
                [
                  0.65
                  0.05
                ]
                [
                  0.36
                  1
                ]
              ];
            }
            {
              name = "linear";
              type = "bezier";
              points = [
                [
                  0
                  0
                ]
                [
                  1
                  1
                ]
              ];
            }
            {
              name = "almostLinear";
              type = "bezier";
              points = [
                [
                  0.5
                  0.5
                ]
                [
                  0.75
                  1
                ]
              ];
            }
            {
              name = "quick";
              type = "bezier";
              points = [
                [
                  0.15
                  0
                ]
                [
                  0.1
                  1
                ]
              ];
            }
            {
              name = "easy";
              type = "spring";
              mass = 1;
              stiffness = 71.2633;
              damping = 15.8273644;
            }
          ];
          description = "";
        };
      };
    };

    nixos.hyprland =
      { config, ... }:
      let
        cfg = config.noodle.desktop;
      in
      {
        config = lib.mkIf cfg.hyprland.enable {
          programs.hyprland = {
            enable = true;
            withUWSM = cfg.uwsm.enable;
          };
        };
      };

    homeManager.hyprland =
      { noodle, ... }:
      let
        cfg = noodle.desktop;

        luaInline = lib.generators.mkLuaInline;

        mkBind =
          {
            keybind,
            command,
            mouseOnly ? false,
            useMod ? true,
          }:
          {
            _args = [
              (luaInline (if useMod then ''mod .." + ${keybind}"'' else ''"${keybind}"''))
              (luaInline command)
              { mouse = mouseOnly; }
            ];
          };

        mkCurve =
          {
            name,
            type,
            points ? [ ],
            mass ? null,
            stiffness ? null,
            damping ? null,
          }:
          {
            _args = [
              name
              {
                inherit
                  type
                  mass
                  stiffness
                  damping
                  ;
                points = if points != [ ] then points else null;
              }
            ];
          };
      in
      {
        config = lib.mkIf cfg.hyprland.enable {
          wayland.windowManager.hyprland = {
            enable = true;
            systemd.enable = !cfg.uwsm.enable;

            settings = {
              mod._var = "SUPER";

              monitor = cfg.hyprland.monitors;
              bind = cfg.hyprland.binds |> map mkBind;
              curve = cfg.hyprland.curve |> map mkCurve;
              # animations = cfg.hyprland.animations |> map mkAnimation;
              # window_rule = cfg.hyprland.windowRules |> map mkWindowRule;

              config = {
                animations.enabled = true;

                general = {
                  gaps_in = 5;
                  gaps_out = 10;

                  border_size = 1;

                  col = {
                    active_border = {
                      colors = [
                        "rgba(708090ee)"
                        "rgba(7788aaee)"
                      ];
                      angle = 45;
                    };
                    inactive_border = "rgba(191919ee)";
                  };

                  resize_on_border = false;
                  allow_tearing = false;

                  layout = "dwindle";
                };

                input = {
                  kb_layout = "us";
                  kb_variant = "";
                  kb_model = "";
                  kb_options = "";
                  kb_rules = "";

                  follow_mouse = 1;
                  sensitivity = 0;

                  touchpad.natural_scroll = false;
                };

                dwindle.preserve_split = true;
                master.new_status = "master";
                scrolling.fullscreen_on_one_column = true;

                misc = {
                  force_default_wallpaper = 1;
                  disable_hyprland_logo = true;
                };

                decoration = {
                  rounding = 0;
                  rounding_power = 2;

                  active_opacity = 1;
                  inactive_opacity = 1;

                  shadow = {
                    enabled = true;
                    range = 4;
                    render_power = 3;
                    color = "rgba(08080888)";
                  };

                  blur = {
                    enabled = false;
                    size = 3;
                    passes = 2;
                    vibrancy = 0.1696;
                  };
                };
              };
            };
          };
        };
      };
  };
}
