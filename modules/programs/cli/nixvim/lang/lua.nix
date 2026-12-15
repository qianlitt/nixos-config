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
      lsp.servers.lua_ls.enable = true;
      plugins = {
        lazydev = {
          enable = true;
          lazyLoad.settings.ft = "lua";
        };
        blink-cmp.settings.sources = {
          providers.lazydev = {
            name = "LazyDev";
            module = "lazydev.integrations.blink";
            score_offset = 100;
          };
          per_filetype.lua = ["lazydev" "lsp" "path" "snippets" "buffer"];
        };
        conform-nvim.settings = {
          formatters_by_ft.lua = ["stylua"];
          formatters.stylua.command = lib.getExe pkgs.stylua;
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [lua luadoc luap]);
      };
    };
  };
}
