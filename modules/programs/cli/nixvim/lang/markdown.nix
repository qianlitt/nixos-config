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
      plugins = {
        conform-nvim.settings = {
          formatters_by_ft.markdown = ["mdformat" "prettier"];
          formatters = {
            mdformat.command = lib.getExe pkgs.mdformat;
            prettier.command = lib.getExe' pkgs.prettier "prettier";
          };
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [markdown markdown_inline]);
      };
    };
  };
}
