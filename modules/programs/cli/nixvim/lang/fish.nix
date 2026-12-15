{
  flake.modules.homeManager."nixvim.language" = {
    config,
    lib,
    pkgs,
    ...
  }: {
    programs.nixvim = {
      extraPackages = [pkgs.fish];
      plugins = {
        treesitter.grammarPackages = lib.mkAfter [config.programs.nixvim.plugins.treesitter.package.builtGrammars.fish];
        conform-nvim.settings = {
          formatters_by_ft.fish = ["fish_indent"];
          formatters.fish_indent.command = lib.getExe' pkgs.fish "fish_indent";
        };
        lint.lintersByFt.fish = ["fish"];
      };
    };
  };
}
