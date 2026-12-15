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
      lsp.servers.tinymist = {
        enable = true;
        config.settings = {
          exportPdf = "onType";
          formatterMode = "typstyle";
        };
      };
      plugins = {
        conform-nvim.settings = {
          formatters_by_ft.typst = ["typstyle"];
          formatters.typstyle.command = lib.getExe pkgs.typstyle;
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [typst]);
      };
    };
  };
}
