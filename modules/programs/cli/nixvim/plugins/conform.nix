{
  flake.modules.homeManager."nixvim.plugins" = {
    programs.nixvim = {
      extraFiles."lua/nixvim/editing.lua".source = ../utils/editing.lua;
      plugins.conform-nvim = {
        enable = true;
        lazyLoad.settings = {
          event = "BufWritePre";
          cmd = "ConformInfo";
        };
        settings = {
          default_format_opts.lsp_format = "fallback";
          format_on_save.__raw = ''require("nixvim.editing").on_save'';
        };
      };
      keymaps = [
        {
          key = "<leader>cf";
          mode = ["n" "x"];
          action.__raw = ''function() require("conform").format({ async = true }) end'';
          options.desc = "Format Buffer or Selection";
        }
        {
          key = "<leader>cF";
          mode = ["n" "x"];
          action.__raw = ''function() require("conform").format({ async = true, formatters = { "injected" }, lsp_format = "never" }) end'';
          options.desc = "Format Injected Languages";
        }
      ];
    };
  };
}
