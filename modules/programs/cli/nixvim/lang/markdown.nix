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
      lsp.servers.marksman.enable = true;
      extraPackages = [pkgs.markdownlint-cli2];
      plugins = {
        lint.lintersByFt.markdown = ["markdownlint-cli2"];
        conform-nvim.settings = {
          formatters_by_ft.markdown = ["prettier"];
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [markdown markdown_inline]);
      };
    };
  };
}
