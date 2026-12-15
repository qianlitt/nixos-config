# nvim-treesitter
#
# Home Page: https://github.com/nvim-treesitter/nvim-treesitter
{
  flake.modules.homeManager."nixvim.plugins" = {config, ...}: {
    programs.nixvim = {
      plugins.ts-comments = {
        enable = true;
        lazyLoad.settings.event = ["BufReadPre" "BufNewFile"];
      };
      opts.foldlevelstart = 99; # 默认打开所有折叠

      plugins.treesitter = {
        enable = true;
        highlight.enable = true; # 启用高亮
        indent.enable = true; # 启用缩进
        folding.enable = true; # 启用折叠

        # 通用解析器，语言专用解析器由 lang/ 下的模块提供。
        grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
          comment
          diff
          make
          printf
          query
          regex
          vim
          vimdoc
        ];
      };
    };
  };
}
