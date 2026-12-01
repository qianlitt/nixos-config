{inputs, ...}: {
  flake.modules.nixos.rin = {
    imports = with inputs.self.lib.modules.nixos;
      [
        profile-cli

        audio
        displayManager
        dolphin
        fcitx5
        fonts
        keyboard
        localsend

        hyprland
        # niri
        noctalia
        game
        stylix
        ai
      ]
      ++ [
        (inputs.self.factory.i18n {lang = "zh";})
      ];

    boot.kernelParams = [
      "acpi_backlight=native" # 笔记本屏幕背光
      "rtw89_core.disable_ps_mode=Y" # 禁用 rtw89 网卡电源管理
    ];
  };
}
