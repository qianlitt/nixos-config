# explorer - 文件浏览器
#
# Docs: https://github.com/folke/snacks.nvim/blob/main/docs/explorer.md
{
  flake.modules.homeManager."nixvim.plugins" = {config, ...}: let
    mkRaw = config.lib.nixvim.mkRaw;
  in {
    programs.nixvim = {
      plugins.snacks.settings.explorer = {
        enabled = true;

        replace_netrw = true; # 替换 netrw
        trash = true; # 删除文件到系统回收站
      };

      keymaps = [
        {
          key = "<leader>fe";
          action = mkRaw ''function() Snacks.explorer({ cwd = require("nixvim.root").get() }) end'';
          options.desc = "Explorer Snacks (root dir)";
        }
        {
          # 打开当前工作目录
          key = "<leader>fE";
          action = mkRaw ''
            function()
              Snacks.explorer()
            end
          '';
          options.desc = "Explorer Snacks (cwd)";
        }
        {
          key = "<leader>e";
          action = "<leader>fe";
          options = {
            desc = "Explorer Snacks (root dir)";
            remap = true;
          };
        }
        {
          key = "<leader>E";
          action = "<leader>fE";
          options = {
            desc = "Explorer Snacks (cwd)";
            remap = true;
          };
        }
      ];
    };
  };
}
