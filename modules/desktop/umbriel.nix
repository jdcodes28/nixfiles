{ inputs, ... }: {
  flake.modules.nixos.desktop = {
    imports = [ inputs.umbriel.nixosModules.default ];
    programs.umbriel.enable = true;
  };

  flake.modules.homeManager.desktop = { config, lib, osConfig, ... }:
  let
    shaderDir = "${config.home.homeDirectory}/dots/configs/umbriel/shaders";
    shader = name: "${shaderDir}/${name}";

    once       = action: { inherit action; repeat = false; };
    locked     = action: { inherit action; allow_when_locked = true; };
    lockedOnce = action: { inherit action; allow_when_locked = true; repeat = false; };
    wheel      = action: { inherit action; cooldown_ms = 150; };

    workspaceBinds = builtins.listToAttrs (builtins.concatMap
      (n: let i = toString n; in [
        { name = "Mod+${i}";      value = "workspace-switch --index ${i}"; }
        { name = "Mod+Ctrl+${i}"; value = "column-move-to-workspace --index ${i}"; }
      ])
      [ 1 2 3 4 5 6 7 8 9 ]);

    directional = prefix: actions: builtins.listToAttrs (builtins.concatMap
      (d: [
        { name = "${prefix}${d.arrow}"; value = actions.${d.dir}; }
        { name = "${prefix}${d.vim}";   value = actions.${d.dir}; }
      ])
      [
        {
          dir   = "left";
          arrow = "Left";
          vim   = "H";
        }

        {
          dir   = "down";
          arrow = "Down";
          vim   = "J";
        }

        {
          dir   = "up";
          arrow = "Up";
          vim   = "K";
        }

        {
          dir   = "right";
          arrow = "Right";
          vim   = "L";
        }
      ]);

    floatingNoMax = { default_floating = true; default_maximize = false; };

    outputs = (lib.foldl'
      (acc: m: {
        x = acc.x + builtins.floor (m.width / m.scale);

        out = acc.out // {
          ${m.name} = {
            mode      = "${toString m.width}x${toString m.height}@${toString m.refresh}";
            scale     = m.scale;
            transform = "normal";
            position  = [ acc.x 0 ];
          }
          // lib.optionalAttrs m.hdr     { hdr = "auto"; }
          // lib.optionalAttrs m.primary { focus_at_startup = true; };
        };
      })
      { x = 0; out = { }; }
      osConfig.host.monitors).out;
  in
  {
    imports = [ inputs.umbriel.homeModules.default ];

  programs.umbriel = {
      enable = true;

      settings = {
        output = outputs;

        include = {
          files = [
            "${config.programs.umbriel.package}/share/umbriel/effects/window/scanlines/effect.toml"
          ];
        };

        general = {
          autostart = [
            "noctalia"
            "~/dots/scripts/wallpaper_linker.sh"
            "nu ~/dots/scripts/cursor.nu"
          ];

          show_cheatsheet            = false;
          xwayland                   = true;
          xwayland_native_resolution = true;
          xwayland_xsettings         = true;
        };

        environment = {
          NIXOS_OZONE_WL                      = "1";
          QT_QPA_PLATFORM                     = "wayland";
          QT_QPA_PLATFORMTHEME                = "gtk3";
          QT_AUTO_SCREEN_SCALE_FACTOR         = "1";
          QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
          GDK_SCALE                           = "1";
          QT_SCALE_FACTOR                     = "1";
          MOZ_ENABLE_WAYLAND                  = "1";
          ELECTRON_OZONE_PLATFORM_HINT        = "wayland";
          EDITOR                              = "hx";
        };

        events.lid_close = "noctalia msg session lock";

        input = {
          keyboard = {
            layout = "";
            numlock_toggle = true;
          };

          touchpad = {
            tap = true;
            natural_scroll = true;
          };

          mouse.accel_profile = "flat";


          focus.follows_mouse = "off";
        };

        workspaces.back_and_forth = true;

        layout = {
          mode = "scrolling";
          gap = 8;
          extent_presets = [ 0.25 0.333 0.5 0.667 0.75 1.0 ];

          struts = {
            left   = 0;
            right  = 0;
            top    = 0;
            bottom = 0;
          };

          scrolling = {
            default_extent_fraction = 1.0;
            center_focused = "never";
          };
        };

        appearance = {
          prefer_no_csd      = true;
          border_width       = 4;
          outer_border_width = 0;
          corner_radius      = 12;
          drag_opacity       = 0.75;
          opaque_fullscreen  = true;

          tab_bar = {
            title_format = "";
            position     = "top";
            height       = 4;
          };

          title_bar = {
            mode   = "off";
            height = 22;
            font   = "TX-02 10";
          };

          blur = {
            enabled    = true;
            passes     = 4;
            radius     = 4;
            noise      = 0.05;
            saturation = 2.0;
          };

          shadow = {
            enabled  = true;
            softness = 11;
            offset_x = 0;
            offset_y = 0;
          };
        };

        colors = {
          shadow = "#000000";

          border = {
            focused   = "#00FFFFAA";
            unfocused = "#777777AA";
            outer     = "#00000000";
          };
        };

        effects = {
          border = "border_animation";
          cursor = "cursor_animation";
          border_unfocused = false;

          preset = {
            border_animation = {
              kind = "border";
              shader = shader "borders/shader.glsl";
              animated = true;
              speed = 1.00;
            };

            castflash = {
              kind = "border";
              shader = shader "borders/cast_flash.glsl";
              animated = true;
              speed = 0.75;
            };

            cursor_animation = {
              kind = "cursor";
              shader = shader "cursors/shader.glsl";
            };

            scratchpad_animation = {
              kind = "border";
              shader = shader "borders/scratchpad.glsl";
              animated = true;
              speed = 1.00;
            };

            window_animation = {
              kind = "animation";
              shader = shader "windows/shader.glsl";
            };
          };
        };

        animation = {
          enabled = true;

          windows_drag = {
            physics = true;
            stiffness = 1.0;
            damping = 4.0;
            coupling = 20.0;
            pointer_response = 2.0;
            max_displacement_px = 125.0;
            settle_after_pause_s = 0.25;
          };

          windows_out = {
            enabled = true;
            duration_ms = 750;
            curve = "easeout";
            effect = "window_animation";
          };

          windows_opacity.enabled = true;

          dim_unfocused = {
            enabled = true;
            dim = 0.5;
          };
        };

        hot_corners.top_left = {
          enabled = true;
          action = "overview-open";
          delay_ms = 500;
        };

        scratchpad = [
          {
            name = "random";
            layout.mode = "scrolling";
            proportional_size = true;
          }
        ];

        window_rule = [
          {
            blur           = true;
            blur_optimized = false;
            blur_popups    = true;
            opacity        = 0.96;
          }

          {
            match.app_id = "noctalia";
            opacity = 1.0;
          }

          {
            match.is_scratchpad = true;
            border_effect = "scratchpad_animation";
          }

          {
            match.app_id = [
              "telegram"
              "firefox"
              "noctalia"
            ];

            blur_popups = false;
          }

          {
            match.app_id = "firefox$";
            match.title = "^Picture-in-Picture$";
            default_floating = true;
          }

          {
            match.app_id = [
              "herdr_app"
              "kitty"
              "mpv"
              "okular"
              "telegram"
              "vesktop"
              "zathura"
              "Zed"
            ];

            window_effect = "scanlines";
          }

          {
            match.app_id = "zathura";
            blur_client_requests = false;
          }

          {
            match = {
              is_fullscreen = true;

              title = [
                "Twitch"
                "YouTube"
              ];
            };

            window_effect = "scanlines";
          }

          ({
            match.app_id = [
              "brave-.*-Default"
              "chrome-.*-Default"
              "org\\.gnome\\.Calculator"
              "org\\.gnome\\.clocks"
              "org\\.gnome\\.FileRoller"
              "mpv"
              "swayimg"
            ];
          } // floatingNoMax)

          ({
            match.app_id = [
              "^brave"
              "^chrome"
              "^helium"
            ];

            match.title = "^Bitwarden";
            block_capture = true;
          } // floatingNoMax)

          ({
            match.app_id = "firefox";
            match.title = "^Extension";
          } // floatingNoMax)

          ({
            match.title = "Task Manager";

            default_floating_size = {
              width = 0.33;
              height = 0.33;
            };

          } // floatingNoMax)

          {
            match.app_id = [
              "^org\\.keepassxc\\.KeePassXC$"
              "^org\\.gnome\\.World\\.Secrets$"
              "1password"
              "Bitwarden"
            ];

            block_capture = true;
          }

          {
            match.is_focused = false;
            border_effect = "off";
            opacity = 0.75;
          }

          {
            match.is_cast_target = true;
            border_color_focused = "#FFAA00CC";
            border_color_unfocused = "#996600CC";
            border_effect = "castflash";
          }
        ];

        layer_rule = [
          {
            match.namespace   = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$";
            blur              = true;
            blur_ignore_alpha = 0.5;
            blur_optimized    = false;
            blur_popups       = true;
          }

          {
            match.namespace = "^noctalia-(panel|attached-panel)$";
            dim_behind = 0.33;
          }

          {
            match.namespace = "rofi";
            dim_behind = 0.33;
          }
        ];

        keybinds = {
          "Alt+Tab" = "window-switcher-hold all";
          "Mod+Shift+Slash" = once "cheatsheet-toggle";

          "Mod+E"      = once "spawn luciole";
          "Mod+Return" = once "spawn kitty";
          "Mod+D"      = once "spawn rofi -show";
          "Mod+T"      = once "spawn ~/dots/scripts/themes.nu";
          "Mod+M"      = once "spawn rofimoji --selector-args='-config ~/dots/configs/rofi/rofimoji.rasi' --hidden-descriptions -a copy type -s light";

          "Mod+Space"   = once "spawn noctalia msg panel-toggle launcher";
          "Super+Alt+L" = once "spawn noctalia msg panel-toggle session";
          "Mod+N"       = once "spawn noctalia msg panel-toggle control-center notifications";
          "Alt+V"       = once "spawn noctalia msg panel-toggle clipboard";

          "XF86AudioRaiseVolume"  = locked     "spawn noctalia msg volume-up";
          "XF86AudioLowerVolume"  = locked     "spawn noctalia msg volume-down";
          "XF86AudioMute"         = lockedOnce "spawn noctalia msg volume-mute";
          "XF86AudioMicMute"      = lockedOnce "spawn noctalia msg mic-mute";
          "XF86AudioPlay"         = lockedOnce "spawn noctalia msg media toggle";
          "XF86AudioStop"         = lockedOnce "spawn noctalia msg media stop";
          "XF86AudioPrev"         = locked     "spawn noctalia msg media previous";
          "XF86AudioNext"         = locked     "spawn noctalia msg media next";
          "XF86MonBrightnessUp"   = locked     "spawn noctalia msg brightness-up";
          "XF86MonBrightnessDown" = locked     "spawn noctalia msg brightness-down";

          "Mod+O" = once "overview-toggle";
          "Mod+Q" = once "window-close";

          "Mod+Home"      = "column-focus-first";
          "Mod+End"       = "column-focus-last";
          "Mod+Ctrl+Home" = "column-move-to-first";
          "Mod+Ctrl+End"  = "column-move-to-last";

          "Mod+Page_Down" = "workspace-next";
          "Mod+Page_Up"   = "workspace-previous";
          "Mod+U"         = "workspace-next";
          "Mod+I"         = "workspace-previous";

          "Mod+Ctrl+Page_Down" = "column-move-to-workspace-next";
          "Mod+Ctrl+Page_Up"   = "column-move-to-workspace-previous";
          "Mod+Ctrl+U"         = "column-move-to-workspace-next";
          "Mod+Ctrl+I"         = "column-move-to-workspace-previous";

          "Mod+Shift+Page_Down" = "workspace-move-down";
          "Mod+Shift+Page_Up"   = "workspace-move-up";
          "Mod+Shift+U"         = "workspace-move-down";
          "Mod+Shift+I"         = "workspace-move-up";

          "Mod+Alt+Shift+L" = "workspace-move-to-output-left";
          "Mod+Alt+Shift+R" = "workspace-move-to-output-right";

          "Mod+WheelDown"      = wheel "workspace-next";
          "Mod+WheelUp"        = wheel "workspace-previous";
          "Mod+Ctrl+WheelDown" = wheel "column-move-to-workspace-next";
          "Mod+Ctrl+WheelUp"   = wheel "column-move-to-workspace-previous";

          "Mod+WheelRight"      = "window-focus-right";
          "Mod+WheelLeft"       = "window-focus-left";
          "Mod+Ctrl+WheelRight" = "column-move-right";
          "Mod+Ctrl+WheelLeft"  = "column-move-left";

          "Mod+Shift+WheelDown"      = "window-focus-right";
          "Mod+Shift+WheelUp"        = "window-focus-left";
          "Mod+Ctrl+Shift+WheelDown" = "column-move-right";
          "Mod+Ctrl+Shift+WheelUp"   = "column-move-left";

          "Mod+BracketLeft"  = "window-consume-or-expel-left";
          "Mod+BracketRight" = "window-consume-or-expel-right";
          "Mod+Comma"        = "window-consume-from-right";
          "Mod+Period"       = "window-consume-or-expel-right";

          "Mod+R"           = "window-cycle-primary-extent";
          "Mod+Shift+R"     = "window-cycle-secondary-extent";
          "Mod+Minus"       = "window-modify-primary-extent -0.1";
          "Mod+Equal"       = "window-modify-primary-extent +0.1";
          "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
          "Mod+Shift+Equal" = "window-modify-secondary-extent +0.1";

          "Mod+F"                = once "window-toggle-maximize";
          "Mod+Shift+F"          = once "window-toggle-fullscreen";
          "Ctrl+Alt+Shift+F"     = once "window-toggle-maximize-to-edges";
          "Mod+Ctrl+Alt+Shift+F" = once "window-toggle-windowed-fullscreen";

          "Mod+C"       = "column-center";
          "Mod+Shift+C" = once "window-center";

          "Mod+V"       = once "window-toggle-floating";
          "Mod+Shift+V" = once "window-focus-switch-floating";
          "Mod+W"       = once "column-toggle-tabbed";

          "Print"      = once "spawn noctalia msg screenshot-fullscreen all";
          "Ctrl+Print" = once "spawn noctalia msg screenshot-region --annotate";
          "Alt+Print"  = once "spawn noctalia msg screenshot-fullscreen pick";
          "Mod+Print"  = once "spawn umbriel msg screenshot-window";
          "Mod+P"      = once "spawn noctalia msg color-pick";

          "Mod+Escape"      = { action = "shortcuts-inhibit-toggle"; allow_when_inhibited = true; repeat = false; };
          "Mod+Shift+E"     = once "session-quit";
          "Ctrl+Alt+Delete" = once "session-quit";
          "Mod+Shift+P"     = once "dpms-off";

          "Mod+S"       = once "scratchpad-toggle random";
          "Mod+Shift+S" = once "window-toggle-scratchpad random";
          "Mod+Tab"     = once "scratchpad-focus-next random";
        }

        // directional "Mod+" {
          left  = "window-focus-left";
          down  = "window-focus-down";
          up    = "window-focus-up";
          right = "window-focus-right";
        }

        // directional "Mod+Ctrl+" {
          left  = "column-move-left";
          down  = "window-move-down";
          up    = "window-move-up";
          right = "column-move-right";
        }

        // directional "Mod+Shift+" {
          left  = "output-focus-left";
          down  = "output-focus-down";
          up    = "output-focus-up";
          right = "output-focus-right";
        }

        // directional "Mod+Shift+Ctrl+" {
          left  = "column-move-to-output-left";
          down  = "column-move-to-output-down";
          up    = "column-move-to-output-up";
          right = "column-move-to-output-right";
        }
        // workspaceBinds;
      };
    };
  };
}
