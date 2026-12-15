{
  flake.modules.homeManager."nixvim.extra.test" = {pkgs, ...}: {
    programs.nixvim = {
      extraPackages = [
        pkgs.stdenv.cc
        pkgs.cargo-nextest
        (pkgs.python3.withPackages (ps: [ps.pytest]))
      ];
      plugins.neotest = {
        enable = true;
        adapters = {
          python.enable = true;
          rust = {
            enable = true;
            settings = {
              dap_adapter = "lldb";
              args = ["--show-progress" "none" "--cargo-quiet"];
            };
          };
        };
      };
      plugins.which-key.settings.spec = [
        {
          __unkeyed-1 = "<leader>t";
          group = "test";
        }
      ];
      keymaps = let
        test = key: action: desc: {
          key = "<leader>t${key}";
          action.__raw = "function() require('neotest').${action} end";
          options.desc = desc;
        };
      in [
        (test "t" "run.run(vim.fn.expand('%:p'))" "Run File")
        (test "T" "run.run(require('nixvim.root').get())" "Run Project")
        (test "r" "run.run()" "Run Nearest")
        (test "l" "run.run_last()" "Run Last")
        (test "s" "summary.toggle()" "Toggle Summary")
        (test "o" "output.open({ enter = true })" "Show Output")
        (test "S" "run.stop()" "Stop Test")
      ];
    };
  };
}
