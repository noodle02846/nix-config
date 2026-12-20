{ lib, ... }: {
  flake.modules = {
    generic.hyprland = {
      options.noodle.desktop.hyprland = {
        enable = lib.mkEnableOption ''
          Hyprland wayland compositor
        '';

        setWaylandVariables = lib.mkEnableOption ''
          Wayland specific environment variables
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

          default = [ ];
        };

        curves = lib.mkOption {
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

          default = [ ];
        };

        animations = lib.mkOption {
          type = lib.types.listOf (
            lib.types.submodule {
              options = {
                leaf = lib.mkOption {
                  # TODO: Convert to strict enum list of available tree leafs
                  type = lib.types.str;
                  description = ''
                    Animation leaf in the [tree](https://wiki.hypr.land/configuring/core/animations/#animation-tree)
                  '';
                };

                enabled = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = "";
                };

                speed = lib.mkOption {
                  type = lib.types.number;
                  default = 1;
                  description = ''
                    Animation speed in deciseconds (100ms each)
                  '';
                };

                bezier = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "";
                };

                spring = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "";
                };

                style = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "";
                };
              };
            }
          );

          default = [ ];
        };

        windowRules = lib.mkOption {
          type = lib.types.listOf lib.types.attrs;
          default = [ ];
        };

        workspaceRules = lib.mkOption {
          type = lib.types.listOf lib.types.attrs;
          default = [ ];
        };

        layerRules = lib.mkOption {
          type = lib.types.listOf lib.types.attrs;
          default = [ ];
        };
      };
    };

    nixos.hyprland =
      { config, ... }:
      let
        cfg = config.noodle.desktop;
      in
      {
        config = lib.mkMerge [
          {
            noodle.desktop.hyprland = {
              binds = lib.mkBefore (
                [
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
                )
              );

              curves = lib.mkBefore [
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

              animations = lib.mkBefore [
                {
                  leaf = "global";
                  speed = 10;
                  bezier = "default";
                }
                {
                  leaf = "border";
                  speed = 5.39;
                  bezier = "easeOutQuint";
                }
                {
                  leaf = "windows";
                  speed = 4.79;
                  spring = "easy";
                }
                {
                  leaf = "windowsIn";
                  speed = 4.1;
                  spring = "easy";
                  style = "popin 87%";
                }
                {
                  leaf = "windowsOut";
                  speed = 1.49;
                  bezier = "linear";
                  style = "popin 87%";
                }
                {
                  leaf = "fadeIn";
                  speed = 1.73;
                  bezier = "almostLinear";
                }
                {
                  leaf = "fadeOut";
                  speed = 1.46;
                  bezier = "almostLinear";
                }
                {
                  leaf = "fade";
                  speed = 3.03;
                  bezier = "quick";
                }
                {
                  leaf = "layers";
                  speed = 3.81;
                  bezier = "easeOutQuint";
                }
                {
                  leaf = "layersIn";
                  speed = 4;
                  bezier = "easeOutQuint";
                  style = "fade";
                }
                {
                  leaf = "layersOut";
                  speed = 1.5;
                  bezier = "linear";
                  style = "fade";
                }
                {
                  leaf = "fadeLayersIn";
                  speed = 1.79;
                  bezier = "almostLinear";
                }
                {
                  leaf = "fadeLayersOut";
                  speed = 1.39;
                  bezier = "almostLinear";
                }
                {
                  leaf = "workspaces";
                  speed = 1.94;
                  bezier = "almostLinear";
                  style = "fade";
                }
                {
                  leaf = "workspacesIn";
                  speed = 1.21;
                  bezier = "almostLinear";
                  style = "fade";
                }
                {
                  leaf = "workspacesOut";
                  speed = 1.94;
                  bezier = "almostLinear";
                  style = "fade";
                }
                {
                  leaf = "zoomFactor";
                  speed = 7;
                  bezier = "quick";
                }
              ];

              windowRules = lib.mkBefore [
                {
                  name = "suppress-maximize-events";
                  match.class = ".*";
                  suppress_event = "maximize";
                }
                {
                  name = "fix-xwayland-drags";
                  match = {
                    class = "^$";
                    title = "^$";
                    xwayland = true;
                    float = true;
                    fullscreen = false;
                    pin = false;
                  };
                  no_focus = true;
                }
                {
                  name = "move-hyprland-run";
                  match.class = "hyprland-run";
                  move = "20 monitor_h-120";
                  float = true;
                }
              ];
            };
          }

          (lib.mkIf cfg.hyprland.enable {
            programs.hyprland = {
              enable = true;
              withUWSM = cfg.uwsm.enable;
            };
          })

          (lib.mkIf (cfg.hyprland.enable && cfg.hyprland.setWaylandVariables) {
            environment.sessionVariables = {
              "NIXOS_OZONE_WL" = "1";
            };
          })
        ];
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

        mkAnimation =
          {
            leaf,
            enabled,
            speed,
            bezier ? null,
            spring ? null,
            style ? null,
          }:
          {
            _args = [
              {
                inherit
                  leaf
                  enabled
                  speed
                  bezier
                  spring
                  style
                  ;
              }
            ];
          };

        mkRule = rule: { _args = [ rule ]; };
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
              curve = cfg.hyprland.curves |> map mkCurve;
              animation = cfg.hyprland.animations |> map mkAnimation;
              window_rule = cfg.hyprland.windowRules |> map mkRule;
              workspace_rule = cfg.hyprland.workspaceRules |> map mkRule;
              layer_rule = cfg.hyprland.layerRules |> map mkRule;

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
                    enabled = true;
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
