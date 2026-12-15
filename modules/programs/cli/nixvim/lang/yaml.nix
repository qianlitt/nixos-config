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
      lsp.servers.yamlls.enable = true;
      plugins = {
        schemastore.yaml.enable = true;
        conform-nvim.settings = {
          formatters_by_ft.yaml = ["yamlfmt"];
          formatters.yamlfmt.command = lib.getExe pkgs.yamlfmt;
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [yaml]);
      };
    };
  };
}
