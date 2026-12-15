{
  flake.modules.homeManager."nixvim.language" = {
    config,
    lib,
    pkgs,
    ...
  }: let
    inherit (config.programs.nixvim.plugins.treesitter.package) builtGrammars;
    prettierFormatters = {
      __unkeyed-1 = "prettierd";
      __unkeyed-2 = "prettier";
      timeout_ms = 2000;
      stop_after_first = true;
    };
  in {
    programs.nixvim = {
      lsp.servers.ts_ls.enable = true;
      plugins = {
        conform-nvim.settings = {
          formatters_by_ft = {
            javascript = prettierFormatters;
            javascriptreact = prettierFormatters;
            typescript = prettierFormatters;
            typescriptreact = prettierFormatters;
          };
          formatters = {
            prettierd.command = lib.getExe pkgs.prettierd;
            prettier.command = lib.getExe' pkgs.prettier "prettier";
          };
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [javascript jsdoc json tsx typescript html]);
      };
    };
  };
}
