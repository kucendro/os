{
  config,
  inputs,
  flakeDir,
  lib,
  ...
}:
let
  lockOutputs = {
    "eDP-1" = {
      w = 1920;
      h = 1200;
      mm = 300;
    };
    "DP-1" = {
      w = 3440;
      h = 1440;
      mm = 800;
    };
  };

  lockWidgets = lib.concatMapAttrs (
    output:
    {
      w,
      h,
      mm,
    }:
    let
      s = h / 1200.0;
      px = len: len * w / mm;
      gap = px 5.0;
      mediaWidth = px 30.0;
      mediaHeight = px 52.0;
      place = cx: cy: bw: bh: {
        inherit output cx cy;
        box_width = bw;
        box_height = bh;
        rotation = 0.0;
        placement_width = w * 1.0;
        placement_height = h * 1.0;
      };
    in
    {
      "time@${output}" = place (w / 2.0) (h / 2.0) (480 * s) (160 * s) // {
        type = "clock";
        settings = {
          format = "{:%H:%M}";
          center_text = true;
          background = false;
          shadow = false;
        };
      };
      "media@${output}" =
        place (gap + mediaWidth / 2.0) (h - gap - mediaHeight / 2.0) mediaWidth mediaHeight
        // {
          type = "media_player";
          settings = {
            layout = "vertical";
            background = false;
            shadow = false;
            hide_when_no_media = true;
          };
        };
      "lockscreen-login-box@${output}" = place (w / 2.0) (h * 88 / 100.0) 400.0 70.0 // {
        type = "login_box";
        settings = {
          layout = "compact";
          background_opacity = 0.0;
          input_radius = 6.0;
          show_login_button = false;
          show_session_buttons = false;
          show_unlock_hint = false;
          show_media = false;
          show_weather = false;
          show_caps_lock = true;
          show_keyboard_layout = true;
        };
      };
    }
  ) lockOutputs;

  capsule = id: members: {
    inherit id members;
    radius = 0.0;
  };
in
{
  wayland.windowManager.hyprland.settings.layer_rule = [
    {
      name = "noctalia-no-anim";
      match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
      no_anim = true;
    }
  ];

  programs.noctalia = {
    enable = true;

    customPalettes.stylix.light = {
      mPrimary = "#333333";
      mOnPrimary = "#cccccc";
      mSecondary = "#474747";
      mOnSecondary = "#cccccc";
      mTertiary = "#727272";
      mOnTertiary = "#ffffff";
      mError = "#c67777";
      mOnError = "#1e1e1e";
      mSurface = "#cccccc";
      mOnSurface = "#333333";
      mSurfaceVariant = "#c2c2c2";
      mOnSurfaceVariant = "#555555";
      mOutline = "#9a9a9a";
      mShadow = "#000000";
      mHover = "#aeaeae";
      mOnHover = "#1e1e1e";
      inherit (config.programs.noctalia.customPalettes.stylix.dark) terminal;
    };

    settings = {

      shell = {
        avatar_path = "${inputs.secrets}/jensen.jpg";
        lang = "en";
        telemetry_enabled = false;
        clipboard_enabled = true;
        clipboard_auto_paste = "off";
        settings_show_advanced = true;
        corner_radius_scale = 0.5;

        panel = {
          transparency_mode = "glass";
          launcher_placement = "floating";
          launcher_position = "center";
          control_center_placement = "attached";
          wallpaper_placement = "attached";
          session_placement = "attached";
        };

        launcher = {
          categories = true;
          show_icons = true;
          app_grid = true;
          sort_by_usage = true;
        };
      };

      wallpaper = {
        enabled = false;
        directory = "${config.home.homeDirectory}/${flakeDir}/display/wallpapers";
        automation = {
          enabled = false;
          interval_seconds = 300;
          order = "alphabetical";
          recursive = true;
        };
      };

      backdrop.enabled = false;

      notification = {
        enable_daemon = true;
        show_app_name = true;
        show_actions = false;
        layer = "overlay";
      };

      osd = {
        position = "top_center";
      };

      lockscreen = {
        enabled = true;
        allow_empty_password = true;
        blurred_desktop = false;
        blur_intensity = 0.0;
        transition = [ "zoom" ];
        transition_duration = 450;
        wallpaper = "${config.stylix.image}";
      };

      lockscreen_widgets = {
        enabled = true;
        schema_version = 2;
        widget_order = lib.attrNames lockWidgets;
        widget = lockWidgets;
      };

      idle.behavior = {
        lock = {
          enabled = true;
          timeout = 300;
          action = "lock";
        };
        "screen-off" = {
          enabled = false;
          timeout = 120;
          action = "screen_off";
        };
      };

      nightlight = {
        enabled = true;
        force = false;
        temperature_day = 5000;
        temperature_night = 4000;
      };

      location = {
        auto_locate = true;
        address = "Pardubice";
      };

      weather = {
        enabled = true;
        unit = "celsius";
        effects = true;
      };

      calendar = {
        enabled = true;
        account.google = {
          type = "google";
          color = "tertiary";
        };
      };
      control_center.calendar = {
        show_events_card = true;
        show_week_numbers = false;
      };

      audio = {
        enable_overdrive = false;
        enable_sounds = false;
      };

      brightness.enable_ddcutil = true;

      system.monitor.enabled = true;

      dock.enabled = false;

      plugins = {
        enabled = [
          "icefish/phone-connect"
          "rylos/tailnet"
          "rylos/syncthing"
          "8bury/lid-guard"
          "dunarand/tmux-provider"
        ];
        auto_update = "all";
      };

      plugin_settings = {
        "icefish/phone-connect" = {
          state_update_interval = 10;
          battery_display = "icon";
        };
      };

      bar.main = {
        position = "top";
        thickness = 32;
        auto_hide = false;
        reserve_space = true;
        margin_edge = 0;
        margin_ends = 0;
        radius = 0;
        background_opacity = 0.55;
        compositor_blur = true;
        shadow = false;
        hover_highlight = false;
        padding = 16;
        widget_spacing = 8;

        start = [
          "launcher"
          "gap"
          "workspaces"
          "gap"
          "active_window"
        ];
        center = [ "clock" ];
        end = [
          "media"
          "group:connectivity"
          "group:status"
          "group:system"
        ];

        capsule_group = [
          (capsule "connectivity" [
            "bar"
            "tailnet"
            "syncthing"
            "bluetooth"
            "lidguard"
          ])
          (capsule "status" [
            "volume"
            "network"
            "battery"
          ])
          (capsule "system" [
            "notifications"
            "clipboard"
            "tray"
          ])
        ];
      };

      widget = {
        launcher.custom_image = "${./icon.png}";
        gap = {
          type = "spacer";
          length = 16;
        };

        workspaces = {
          show_labels = false;
          pill_scale = 0.5;
          focused_output_only = true;
          hide_when_empty = true;
          focused_color = "primary";
          occupied_color = "outline_variant";
          empty_color = "outline_variant";
        };

        active_window.display = "icon_only";

        clock = {
          format = "{:%H:%M}";
          tooltip_format = "{:%A %d %B}";
          font_weight = 500;
        };

        media = {
          album_art_only = true;
          hide_when_no_media = true;
        };

        bar.type = "icefish/phone-connect:bar";
        tailnet = {
          type = "rylos/tailnet:bar";
          show_count = false;
          show_ip = false;
        };
        syncthing = {
          type = "rylos/syncthing:bar";
          show_pending = false;
        };
        bluetooth.show_label = false;
        lidguard.type = "8bury/lid-guard:lid-guard";
        volume = {
          show_label = false;
          actions.middle = "exec pwvucontrol";
        };
        network = {
          show_label = false;
          vpn_status = "both";
        };
        battery = {
          display_mode = "glyph";
          show_label = false;
        };
        notifications.hide_when_no_unread = true;
        tray.drawer = true;
      };
    };
  };
}
