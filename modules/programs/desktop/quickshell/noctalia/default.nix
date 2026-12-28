{inputs, ...}: {
  flake-file.inputs = {
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  flake.modules.nixos.noctalia = {lib, ...}: {
    # 缓存配置
    nix.settings = {
      substituters = lib.mkOrder 700 ["https://noctalia.cachix.org"];
      trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
    };
    networking.networkmanager.enable = lib.mkDefault true;
    hardware.bluetooth.enable = true;
    services = {
      # 为日历、剪贴板和通知历史提供 Secret Service。
      gnome.gnome-keyring.enable = true;
      power-profiles-daemon.enable = true;
      upower.enable = true;
    };
  };

  flake.modules.homeManager.noctalia = {pkgs, ...}: let
    nixSnowflakeIcon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
  in {
    imports = [inputs.noctalia.homeModules.default];

    programs.noctalia = {
      enable = true;

      settings = {
        bar.default = {
          background_opacity = 0.7;
          margin_edge = 10;

          start = ["launcher" "cpu" "temp" "ram" "network_tx" "network_rx" "media"];
          center = ["workspaces"];
          end = ["tray" "notifications" "clipboard" "clock" "date" "volume" "brightness" "battery" "session"];
        };

        brightness.enable_ddcutil = true;

        calendar.enabled = true;

        control_center.shortcuts = map (type: {inherit type;}) [
          "wifi"
          "bluetooth"
          "caffeine"
          "nightlight"
          "noctalia/screen_recorder:toggle"
          "power_profile"
        ];

        plugins.enabled = ["noctalia/screen_recorder"];

        location.auto_locate = false;
        lockscreen.blurred_desktop = false;
        lockscreen_widgets = {
          enabled = true;
          schema_version = 2;
          grid = {
            cell_size = 16;
            major_interval = 4;
            visible = true;
          };
        };

        shell = {
          avatar_path = "~/.face/Milk_Tea.png";
          date_format = "%x, %A";
          external_ip_enabled = true;
          launch_apps_as_systemd_services = true;
          screen_time_enabled = true;
          panel = {
            floating_offset = 0;
            transparency_mode = "glass";
          };
        };

        theme = {
          builtin = "Catppuccin";
          community_palette = "Oxocarbon";
          custom_palette = "stylix";
          mode = "dark";
          source = "builtin";
          wallpaper_scheme = "m3-content";
        };

        wallpaper = {
          directory = "~/Pictures/Wallpapers";
          automation = {
            enabled = true;
            interval_seconds = 6000;
          };
        };

        widget = {
          clock.vertical_format = "%H\\n%M";
          cpu.show_value = false;
          date = {
            format = "%x, %A";
            vertical_format = "周%a";
          };
          launcher = {
            custom_image = nixSnowflakeIcon;
            custom_image_colorize = true;
          };
          media = {
            hide_when_no_media = true;
            title_scroll = "on_hover";
          };
          network = {
            enabled = true;
            show_label = false;
          };
          network_rx.network_speed_compact = true;
          network_tx.network_speed_compact = true;
          notifications.hide_when_no_unread = true;
          ram.show_value = false;
          sysmon.stat = "gpu_usage";
          temp.show_value = false;
          tray.drawer = true;
        };
      };
    };

    home.packages = with pkgs; [
      # 剪贴板工具
      cliphist
      wl-clipboard

      gpu-screen-recorder # Screen Recorder 插件依赖
      ddcutil # 显示器亮度调节工具
    ];
  };
}
