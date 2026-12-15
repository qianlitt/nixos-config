# nvim-lint - lint plugin
#
# Home Page: https://github.com/mfussenegger/nvim-lint
{
  flake.modules.homeManager."nixvim.plugins" = {
    programs.nixvim = {
      plugins.lint = {
        enable = true;

        lazyLoad.settings.event = "BufWritePost";

        autoCmd = {
          event = ["BufWritePost"]; # 保存时运行
          callback.__raw = ''require("nixvim.editing").lint'';
        };
      };
    };
  };
}
