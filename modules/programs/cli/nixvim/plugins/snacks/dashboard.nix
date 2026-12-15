# dashboard - 仪表盘
#
# Docs: https://github.com/folke/snacks.nvim/blob/main/docs/dashboard.md
{
  flake.modules.homeManager."nixvim.plugins" = {
    programs.nixvim.plugins.snacks.settings.dashboard = {
      enabled = true;
      preset = {
        # 由该网站生成: https://www.asciiart.eu/text-to-ascii-art
        header = ''
          ███╗   ██╗██╗██╗  ██╗██╗   ██╗██╗███╗   ███╗
          ████╗  ██║██║╚██╗██╔╝██║   ██║██║████╗ ████║
          ██╔██╗ ██║██║ ╚███╔╝ ██║   ██║██║██╔████╔██║
          ██║╚██╗██║██║ ██╔██╗ ╚██╗ ██╔╝██║██║╚██╔╝██║
          ██║ ╚████║██║██╔╝ ██╗ ╚████╔╝ ██║██║ ╚═╝ ██║
          ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝  ╚═══╝  ╚═╝╚═╝     ╚═╝
        '';
        keys = [
          {
            icon = " ";
            key = "f";
            desc = "Find File";
            action = ":lua Snacks.picker.files()";
          }
          {
            icon = " ";
            key = "n";
            desc = "New File";
            action = ":ene | startinsert";
          }
          {
            icon = " ";
            key = "g";
            desc = "Find Text";
            action = ":lua Snacks.picker.grep()";
          }
          {
            icon = " ";
            key = "r";
            desc = "Recent Files";
            action = ":lua Snacks.picker.recent()";
          }
          {
            icon = " ";
            key = "c";
            desc = "Config";
            action = ":lua Snacks.picker.files({cwd = vim.fn.stdpath('config')})";
          }
          {
            icon = " ";
            key = "s";
            desc = "Restore Session";
            action = ":lua require('persistence').load()";
          }
          {
            icon = " ";
            key = "q";
            desc = "Quit";
            action = ":qa";
          }
        ];
      };
      sections = [
        {section = "header";}
        {
          section = "keys";
          gap = 1;
          padding = 1;
        }
      ];
    };
  };
}
