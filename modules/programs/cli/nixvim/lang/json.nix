{
  flake.modules.homeManager."nixvim.language" = {
    config,
    lib,
    ...
  }: {
    programs.nixvim = {
      lsp.servers.jsonls.enable = true;
      plugins = {
        schemastore = {
          enable = true;
          json.enable = true;
        };
        conform-nvim.settings.formatters_by_ft = {
          json = ["prettier"];
          jsonc = ["prettier"];
        };
        treesitter.grammarPackages = lib.mkAfter (with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [json]);
      };
    };
  };
}
