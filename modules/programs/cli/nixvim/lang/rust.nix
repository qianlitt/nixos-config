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
      lsp.servers.rust_analyzer = {
        enable = true;
        config.settings.rust-analyzer.check.command = "clippy";
      };
      plugins = {
        conform-nvim.settings = {
          formatters_by_ft.rust = ["rustfmt"];
          formatters.rustfmt.command = lib.getExe pkgs.rustfmt;
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [rust]);
      };
      extraPackages = with pkgs; [rustc cargo clippy];
    };
  };
}
