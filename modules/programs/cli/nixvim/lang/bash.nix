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
      extraPackages = [pkgs.shellcheck pkgs.patch];
      lsp.servers.bashls.enable = true;
      plugins = {
        conform-nvim.settings = {
          formatters_by_ft = {
            bash = ["shellcheck" "shellharden" "shfmt"];
            sh = ["shellcheck" "shellharden" "shfmt"];
          };
          formatters = {
            shellcheck.command = lib.getExe pkgs.shellcheck;
            shellharden.command = lib.getExe pkgs.shellharden;
            shfmt.command = lib.getExe pkgs.shfmt;
          };
        };
        lint.lintersByFt = {
          bash = ["bash"];
          sh = ["shellcheck"];
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [bash]);
      };
    };
  };
}
