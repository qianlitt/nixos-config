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
      lsp.servers = {
        basedpyright = {
          enable = true;
          config.settings.basedpyright = {
            disableOrganizeImports = true;
            analysis.typeCheckingMode = "recommended";
          };
        };
        ruff = {
          enable = true;
          config.on_attach.__raw = "function(client) client.server_capabilities.hoverProvider = false end";
        };
      };
      keymaps = [
        {
          key = "<leader>cv";
          action = "<cmd>VenvSelect<cr>";
          options.desc = "Select Python Environment";
        }
      ];
      plugins = {
        venv-selector = {
          enable = true;
          lazyLoad.settings = {
            ft = "python";
            cmd = "VenvSelect";
          };
        };
        conform-nvim.settings = {
          formatters_by_ft.python = ["ruff_format"];
          formatters.ruff_format.command = lib.getExe pkgs.ruff;
        };
        treesitter.grammarPackages = lib.mkAfter (with builtGrammars; [python]);
      };
    };
  };
}
