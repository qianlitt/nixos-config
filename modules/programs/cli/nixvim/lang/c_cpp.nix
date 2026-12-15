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
      extraPackages = [pkgs.clang-tools];
      lsp.servers.clangd.enable = true;
      plugins = {
        conform-nvim.settings = {
          formatters_by_ft = {
            c = ["clang-format"];
            cpp = ["clang-format"];
          };
          formatters.clang-format.command = lib.getExe' pkgs.clang-tools "clang-format";
        };
        lint.lintersByFt = {
          c = ["clangtidy"];
          cpp = ["clangtidy"];
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [c cpp]);
      };
    };
  };
}
