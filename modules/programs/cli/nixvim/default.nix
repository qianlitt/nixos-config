{inputs, ...}: {
  flake-file.inputs = {
    nixvim = {
      url = "github:nix-community/nixvim";
    };
  };

  flake.modules.homeManager = {
    "nixvim.base" = {
      imports = [
        inputs.nixvim.homeModules.nixvim
        inputs.self.lib.modules.generic.nixvimIcons
      ];

      programs.nixvim = {
        enable = true;

        # 设置主题
        colorschemes.tokyonight.enable = true;

        # 设置 $EDITOR 和 $VISUAL 为 nvim
        defaultEditor = true;

        # 设置 'vi', 'vim' 的别名
        viAlias = true;
        vimAlias = true;

        # 设置剪贴板支持
        clipboard = {
          # 使用 wl-copy
          providers.wl-copy.enable = true;

          # 系统剪贴板
          # unnamed: 在别处可以直接中键粘贴，但不会进入 Ctrl+V 的剪贴板
          # unnamedplus: 在别处可以直接 Ctrl+V 粘贴
          #
          # SSH 环境下禁用系统剪贴板共享
          register.__raw = ''vim.env.SSH_CONNECTION and "" or "unnamedplus"'';
        };

        # 性能优化
        performance.byteCompileLua.enable = true; # 预编译 lua
      };
    };

    "nixvim.full" = {
      imports = with inputs.self.lib.modules; [
        homeManager."nixvim.base"
        homeManager."nixvim.plugins"
        homeManager."nixvim.language"
        # homeManager."nixvim.extra.dap"
        # homeManager."nixvim.extra.test"
      ];
    };
  };
}
