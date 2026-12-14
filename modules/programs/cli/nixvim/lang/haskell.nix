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
      lsp.servers.hls = {
        enable = true;
        # HLS/GHC 放在 PATH 末尾，项目 devShell 里的同名工具优先。
        packageFallback = true;

        ghc = {
          enable = true;
          packageFallback = true;
          package = pkgs.haskellPackages.ghc;
        };

        config.settings.haskell = {
          formattingProvider = "fourmolu";
          # hlint 交给 nvim-lint，避免 HLS 内置 hlint 诊断重复
          plugin.hlint.globalOn = false;
        };
      };

      plugins = {
        conform-nvim.settings = {
          formatters_by_ft.haskell = ["fourmolu"];
          formatters.fourmolu.command = lib.getExe pkgs.fourmolu;
        };

        lint.lintersByFt.haskell = ["hlint"];
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [haskell]);
      };

      extraPackages = with pkgs; [
        fourmolu
        hlint
      ];
    };
  };
}
