{
  flake.modules.homeManager."nixvim.extra.dap" = {pkgs, ...}: {
    programs.nixvim = {
      plugins = {
        dap.enable = true;
        dap-python.enable = true;
        dap-lldb = {
          enable = true;
          settings.codelldb_path = "${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb";
        };
        dap-ui.enable = true;
        dap-virtual-text.enable = true;
      };
      keymaps = let
        dap = key: method: desc: {
          key = "<leader>d${key}";
          action.__raw = "function() require('dap').${method}() end";
          options.desc = desc;
        };
      in [
        (dap "b" "toggle_breakpoint" "Toggle Breakpoint")
        (dap "c" "continue" "Run or Continue")
        (dap "i" "step_into" "Step Into")
        (dap "o" "step_out" "Step Out")
        (dap "O" "step_over" "Step Over")
        (dap "t" "terminate" "Terminate")
        (dap "r" "repl.toggle" "Toggle REPL")
        {
          key = "<leader>du";
          action.__raw = "function() require('dapui').toggle() end";
          options.desc = "Toggle Debug UI";
        }
      ];
    };
  };
}
