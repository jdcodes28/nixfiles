{ config, inputs, ... }:
let
  user = config.username;
in
{
  flake.modules.nixos.desktop = {
    nix.settings = {
      extra-substituters        = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
    };

    # The cursor for the greeter is set in style/cursor.nix.
    services.displayManager.noctalia-greeter = {
      enable                = true;
      passwordlessSyncUsers = [ user ];
    };
  };

  flake.modules.homeManager.desktop = { config, lib, osConfig, ... }:
  let
    home     = config.home.homeDirectory;
    monitors = osConfig.host.monitors;

    placement = m: {
      output           = m.name;
      placement_width  = m.width * 1.0;
      placement_height = m.height * 1.0;
      rotation         = 0.0;
      cx               = m.width / 2.0;
    };

    loginId = m: "lockscreen-login-box@${m.name}";
    clockId = i: "lockscreen-widget-${lib.fixedWidthNumber 16 (i + 1)}";

    loginBox = m: placement m // {
      type       = "login_box";
      box_width  = 720.0;
      box_height = 196.0;
      cy         = m.height * 8 / 9.0;

      settings = {
        background_color     = "surface_container";
        background_opacity   = 0.75;
        background_radius    = 12.0;
        center_password_text = false;
        input_opacity        = 0.75;
        input_radius         = 6.0;
        layout               = "regular";
        show_caps_lock       = true;
        show_keyboard_layout = true;
        show_login_button    = true;
        show_media           = true;
        show_password_reveal = true;
        show_session_buttons = true;
        show_unlock_hint     = true;
        show_weather         = true;
      };
    };

    clock = m: placement m // {
      type       = "clock";
      box_width  = 0.0;
      box_height = 0.0;
      cy         = m.height / 2.0;

      settings = {
        background         = true;
        background_opacity = 0.33;
        clock_style        = "digital";
      };
    };

    indexed = lib.imap0 (i: m: { inherit i m; }) monitors;

    widget_order = map loginId monitors ++ map (x: clockId x.i) indexed;

    widget = lib.listToAttrs (
      map (m: lib.nameValuePair (loginId m) (loginBox m)) monitors
      ++ map (x: lib.nameValuePair (clockId x.i) (clock x.m)) indexed
    );

    wallpaperDirs = lib.listToAttrs (map
      (m: lib.nameValuePair m.name {
        directory = "${home}/Pictures/Wallpapers/" + {
          "1080" = "1080p";
          "1440" = "2k";
          "2160" = "4k";
        }.${toString m.height};
      })
      monitors);
  in
  {
    imports = [ inputs.noctalia.homeModules.default ];

  programs.noctalia = {
      enable = true;
      systemd.enable = true;

      settings = {
        audio.enable_sounds = true;

        backdrop = {
          enabled = true;
          tint_intensity = 0.33;
        };

        bar = {
          default = {
            background_opacity = 0.75;
            center = [ "workspaces" ];
            concave_edge_corners = false;
            contact_shadow = true;

            end = [
              "privacy"
              "lock_keys"
              "tray"
              "notifications"
              "clipboard"
              "network"
              "bluetooth"
              "volume"
              "brightness"
              "battery"
              "clock"
              "control-center"
              "session"
            ];

            margin_edge = 8;
            margin_ends = 8;
            radius      = 16;

            start = [
              "launcher"
              "badge"
              "wallpaper"
              "media"
            ];

            thickness = 28;
            widget_spacing = 11;
          };
        };

        battery.warning_threshold = 20;
        control_center.calendar.show_week_numbers = true;
        desktop_widgets.enabled = false;

        dock = {
          background_opacity = 0.75;
          concave_edge_corners = false;
          icon_shadow = true;
          launcher_position = "end";
          magnification_scale = 2.0;
          radius = 22;
          show_dots = true;
        };

        idle = {
          behavior_order = [
            "lock"
            "screen-off"
            "lock-and-suspend"
          ];

          pre_action_fade_seconds = 15;

          behavior = {
            lock = {
              action = "lock";
              enabled = true;
              timeout = 600;
            };

            lock-and-suspend = {
              action = "lock_and_suspend";
              enabled = false;
              timeout = 900;
            };

            screen-off = {
              action = "screen_off";
              enabled = false;
              timeout = 600;
            };
          };
        };

        location.auto_locate = true;

        lockscreen = {
          blur_intensity = 0.33;
          tint_color     = "#222222";
          tint_intensity = 0.5;
        };

        lockscreen_widgets = {
          enabled = true;
          schema_version = 2;
          inherit widget_order widget;

          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
        };

        nightlight = {
          enabled = true;
          temperature_night = 2800;
        };

        notification = {
          background_opacity = 0.75;
          position = "bottom_right";
        };

        osd = {
          background_opacity = 0.75;
        };

        plugin_settings = {
          "nilsonlinux/rss-notifier" = {
            feeds = [
              "https://inteltechniques.com/blog/rss.xml"
            ];
          };
        };

        plugins.enabled = [ "nilsonlinux/rss-notifier" ];

        shell = {
          avatar_path = "${home}/profile.png";
          external_ip_enabled = true;
          font_family = "Inter";
          greeter_sync.auto_sync = true;
          launch_apps_as_systemd_services = true;
          niri_overview_type_to_launch_enabled = true;
          password_style = "random";
          polkit_agent = true;
          screen_time_enabled = true;
          settings_show_advanced = false;
          settings_window_translucent = true;
          telemetry_enabled = true;
          umbriel_audio_provider_enabled = true;
          umbriel_overview_close_on_launch_enabled = true;

          launcher = {
            compact = true;
            show_app_actions = true;

            providers = {
              emoji.global = true;
              windows.global = true;
            };
          };

          panel = {
            open_near_click_control_center = true;
            open_near_click_wallpaper = true;
            session_placement = "floating";
            session_position = "center";
            transparency_mode = "glass";
          };

          screen_corners = {
            enabled = true;
            size = 24;
          };

          screenshot = {
            annotate = true;
            directory = "${home}/Pictures/Screenshots";
            show_cursor = true;
          };

          shadow = {
            direction = "center";
          };

          window_switcher.mru = true;
        };

        theme = {
          source = "wallpaper";
          wallpaper_scheme = "m3-fruit-salad";

          templates = {
            builtin_ids = [
              "btop"
              "gtk3"
              "gtk4"
              "kitty"
              "luciole"
              "qt"
            ];

            community_ids = [
              "antigravity"
              "bat"
              "claude-code"
              "opencode"
              "rofi"
              "yazi"
              "zed"
              "zellij"
            ];

            enable_builtin_templates = true;
            enable_community_templates = true;
          };
        };

        wallpaper = {
          monitor = wallpaperDirs;
          fill_mode = "stretch";
          per_monitor_directories = true;
          transition_on_startup = true;

          automation = {
            enabled = true;
            interval_seconds = 900;
            pause_on_fullscreen = true;
            random_without_replacement = true;
          };
        };

        weather.unit = "imperial";

        widget = {
          badge.type = "nilsonlinux/rss-notifier:badge";
          bluetooth.hide_when_no_connected_device = true;
          clock.format = "{:%D %H:%M}";

          lock_keys = {
            hide_when_off = true;
            show_scroll_lock = true;
          };

          media = {
            capsule = true;
            capsule_padding = 0;
            hide_when_no_media = true;
            scroll_repeat = "steps";
            show_progress = true;
            title_scroll = "on_hover";
          };

          network.show_label = false;
          notifications.hide_when_no_unread = true;
          privacy.hide_inactive = true;
        };
      };
    };

    programs = {
      kitty.extraConfig     = "include themes/noctalia.conf";
      yazi.theme.flavor     = { dark = "noctalia"; light = "noctalia"; };
      zellij.settings.theme = "noctalia";
    };
  };
}
