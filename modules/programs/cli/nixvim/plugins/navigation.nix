{
  flake.modules.homeManager."nixvim.plugins" = {
    programs.nixvim = {
      plugins = {
        flash = {
          enable = true;
          lazyLoad.settings.lazy = true; # lzn-auto-require 在首次调用时加载
          settings.modes.char.enabled = false;
        };
        grug-far = {
          enable = true;
          lazyLoad.settings.cmd = ["GrugFar" "GrugFarWithin"];
        };
        persistence = {
          enable = true;
          lazyLoad.settings.event = "BufReadPre";
        };
        treesitter-textobjects.enable = true;
      };
      keymaps = let
        bind = mode: key: action: desc: {
          inherit mode key;
          action.__raw = "function() ${action} end";
          options.desc = desc;
        };
        session = key: action: desc: bind "n" "<leader>q${key}" "require('persistence').${action}" desc;
        flash = mode: key: action: bind mode key "require('flash').${action}()" "Flash ${action}";
        move = key: capture: edge: let
          jump = dir: prefix:
            bind ["n" "x" "o"] "${prefix}${key}" ''
              if vim.wo.diff and "${key}" == "c" then
                vim.cmd.normal({ "${prefix}c", bang = true })
                return
              end
              require("nvim-treesitter-textobjects.move").goto_${dir}_${edge}("@${capture}.outer", "textobjects")
            '' "${dir} ${capture} ${edge}";
        in [(jump "next" "]") (jump "previous" "[")];
      in
        [
          (flash ["n" "x" "o"] "s" "jump")
          (flash ["n" "x" "o"] "S" "treesitter")
          (flash "o" "r" "remote")
          (flash ["o" "x"] "R" "treesitter_search")
          (flash "c" "<C-s>" "toggle")
          (session "s" "load()" "Restore Session")
          (session "S" "select()" "Select Session")
          (session "l" "load({ last = true })" "Restore Last Session")
          (session "d" "stop()" "Stop Saving Session")
          (bind ["n" "x"] "<leader>sr" ''
            require("grug-far").open({ prefills = { paths = vim.fn.fnameescape((require("nixvim.root").get())) } })
          '' "Search and Replace (Root Dir)")
        ]
        ++ move "f" "function" "start"
        ++ move "F" "function" "end"
        ++ move "c" "class" "start"
        ++ move "C" "class" "end"
        ++ move "a" "parameter" "start"
        ++ move "A" "parameter" "end";
    };
  };
}
