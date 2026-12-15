{
  flake.modules.homeManager."nixvim.language" = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (config.programs.nixvim.plugins.treesitter.package) builtGrammars;
  in {
    programs.nixvim = {
      extraPackages = [pkgs.prettier];
      lsp.servers = {
        ts_ls.enable = true;
        html.enable = true;
        cssls.enable = true;
        # nvim-lspconfig 仅在检测到项目 Biome 配置时启动。
        biome.enable = true;
      };
      plugins = {
        ts-autotag = {
          enable = true;
          lazyLoad.settings.ft = ["html" "javascriptreact" "typescriptreact" "javascript" "typescript"];
        };
        conform-nvim.settings = {
          formatters_by_ft = lib.genAttrs ["javascript" "javascriptreact" "typescript" "typescriptreact" "html" "css"] (_: ["prettier"]);
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [javascript jsdoc tsx typescript html css]);
      };
    };
  };
}
