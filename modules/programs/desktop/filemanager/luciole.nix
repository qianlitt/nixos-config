{inputs, ...}: {
  flake-file.inputs.luciole.url = "github:noctalia-dev/luciole/cachix";

  flake.modules.nixos.luciole = {
    config,
    lib,
    pkgs,
    ...
  }: {
    imports = [inputs.luciole.nixosModules.default];

    programs.luciole.enable = true;

    services = {
      gvfs.enable = true;
      udisks2.enable = true;
    };

    xdg.portal = {
      enable = true;
      extraPortals = [config.programs.luciole.package pkgs.xdg-desktop-portal-gtk];
      # 会话级配置会覆盖合成器随包提供的配置，需保留原有接口偏好。
      config = {
        hyprland = lib.mkIf config.programs.hyprland.enable {
          default = lib.mkDefault ["hyprland" "gtk"];
          "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
        };
        niri = lib.mkIf config.programs.niri.enable {
          default = lib.mkDefault ["gnome" "gtk"];
          "org.freedesktop.impl.portal.Access" = lib.mkDefault "gtk";
          "org.freedesktop.impl.portal.Notification" = lib.mkDefault "gtk";
          "org.freedesktop.impl.portal.Secret" = lib.mkDefault ["oo7-portal" "gnome-keyring"];
          "org.freedesktop.impl.portal.FileChooser" = lib.mkOverride 90 ["luciole" "gtk"];
        };
      };
    };
  };

  flake.modules.homeManager.luciole = {lib, ...}: {
    imports = [inputs.luciole.homeModules.default];

    programs.luciole = {
      enable = true;
      settings = {
        schema_version = 1;
        browser = {
          view_mode = "list";
          show_preview = true;
          show_hidden = false;
          color_scheme = "auto";
          terminal_command = lib.mkDefault "kitty";
          keybinds = {
            search = ["Ctrl+F" "Ctrl+K"];
            split_view = ["F3"];
            quick_preview = ["space"];
          };
        };
      };
    };
  };
}
