{
  flake.modules.homeManager."nixvim.plugins" = {config, ...}: {
    programs.nixvim = {
      extraFiles."lua/nixvim/lsp.lua".source = ./lsp.lua;
      autoGroups.nixvim_lsp.clear = true;
      autoCmd = [
        {
          event = ["LspAttach" "LspDetach"];
          group = "nixvim_lsp";
          callback.__raw = ''
            function(event)
              vim.schedule(function() require("nixvim.lsp").update(event.buf) end)
            end
          '';
        }
      ];
      keymaps = let
        bind = key: action: desc: {
          inherit key;
          mode = "n";
          action.__raw = action;
          options.desc = desc;
        };
        jump = key: count: severity: desc:
          bind key "function() vim.diagnostic.jump({ count = ${count} * vim.v.count1, severity = ${severity}, float = true }) end" desc;
      in [
        (bind "<leader>cl" "function() Snacks.picker.lsp_config() end" "LSP Info")
        (bind "<leader>cR" "function() Snacks.rename.rename_file() end" "Rename File")
        (bind "<leader>cd" "function() vim.diagnostic.open_float({ scope = 'line' }) end" "Line Diagnostics")
        (jump "]d" "1" "nil" "Next Diagnostic")
        (jump "[d" "-1" "nil" "Previous Diagnostic")
        (jump "]e" "1" "vim.diagnostic.severity.ERROR" "Next Error")
        (jump "[e" "-1" "vim.diagnostic.severity.ERROR" "Previous Error")
        (jump "]w" "1" "vim.diagnostic.severity.WARN" "Next Warning")
        (jump "[w" "-1" "vim.diagnostic.severity.WARN" "Previous Warning")
      ];

      # nvim-lspconfig
      plugins.lspconfig = {
        enable = true;
        lazyLoad.settings.event = ["BufReadPre" "BufNewFile"];
      };

      lsp = {
        inlayHints.enable = true;
      };

      diagnostic.settings = {
        float = true;
        jump = {
          float = false;
          wrap = true;
        };
        severity_sort = true;
        signs.text = {
          "ERROR" = config.nixvimIcons.diagnostics.Error;
          "WARN" = config.nixvimIcons.diagnostics.Warn;
          "HINT" = config.nixvimIcons.diagnostics.Hint;
          "INFO" = config.nixvimIcons.diagnostics.Info;
        };
        underline = true;
        update_in_insert = false;
        virtual_lines = false;
        virtual_text = {
          prefix = "●";
          source = "if_many";
          spacing = 4;
        };
      };
    };
  };
}
