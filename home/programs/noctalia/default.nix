{
  inputs,
  machineName,
  user,
  ...
}:
{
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
        avatar_path = "/home/${user}/profile.png";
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
          directory = "/home/${user}/Pictures/Screenshots";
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

  imports = [
    inputs.noctalia.homeModules.default
    ./${machineName}.nix
  ];
}
