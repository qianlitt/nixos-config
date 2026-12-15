# picker - 模糊搜索
#
# Docs: https://github.com/folke/snacks.nvim/blob/main/docs/picker.md
{
  flake.modules.homeManager."nixvim.plugins" = let
    projectPicker = source: ''function() Snacks.picker.${source}({ cwd = require("nixvim.root").get() }) end'';
    gitPicker = source: ''function() Snacks.picker.${source}({ cwd = require("nixvim.root").git() }) end'';
  in {
    programs.nixvim = {
      plugins.snacks.settings.picker = {
        enabled = true;

        actions.toggle_cwd.__raw = ''
          function(picker)
            local root = require("nixvim.root").get(picker.input.filter.current_buf)
            local cwd = vim.fn.getcwd()
            picker:set_cwd(picker:cwd() == root and cwd or root)
            picker:find()
          end
        '';

        # 设置 picker 窗口快捷键
        win = {
          # 输入窗口
          input.keys = {
            # 关闭 picker 窗口
            "<Esc>" = {
              __unkeyed = ["close"];
              mode = ["n" "i"];
            };
          };

          # 结果列表窗口
          list.keys = {};

          # 预览窗口
          preview.keys = {};
        };
      };

      keymaps = [
        # ── Top Pickers & Explorer ──
        {
          key = "<leader><space>";
          action.__raw = projectPicker "smart";
          options.desc = "Smart Find Files (Root Dir)";
        }
        {
          key = "<leader>,";
          action.__raw = "function() Snacks.picker.buffers() end";
          options.desc = "Buffers";
        }
        {
          key = "<leader>/";
          action.__raw = projectPicker "grep";
          options.desc = "Grep (Root Dir)";
        }
        {
          key = "<leader>:";
          action.__raw = "function() Snacks.picker.command_history() end";
          options.desc = "Command History";
        }
        {
          key = "<leader>n";
          action.__raw = "function() Snacks.picker.notifications() end";
          options.desc = "Notification History";
        }

        # ── find ──
        {
          key = "<leader>fb";
          action.__raw = "function() Snacks.picker.buffers() end";
          options.desc = "Buffers";
        }
        {
          key = "<leader>fc";
          action.__raw = ''function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end'';
          options.desc = "Find Config File";
        }
        {
          key = "<leader>ff";
          action.__raw = projectPicker "files";
          options.desc = "Find Files (Root Dir)";
        }
        {
          key = "<leader>fF";
          action.__raw = "function() Snacks.picker.files({ cwd = vim.fn.getcwd() }) end";
          options.desc = "Find Files (cwd)";
        }
        {
          key = "<leader>fg";
          action.__raw = gitPicker "git_files";
          options.desc = "Find Git Files";
        }
        {
          key = "<leader>fp";
          action.__raw = "function() Snacks.picker.projects() end";
          options.desc = "Projects";
        }
        {
          key = "<leader>fr";
          action.__raw = "function() Snacks.picker.recent() end";
          options.desc = "Recent";
        }

        # ── git ──
        {
          key = "<leader>gb";
          action.__raw = gitPicker "git_branches";
          options.desc = "Git Branches";
        }
        {
          key = "<leader>gl";
          action.__raw = gitPicker "git_log";
          options.desc = "Git Log";
        }
        {
          key = "<leader>gL";
          action.__raw = gitPicker "git_log_line";
          options.desc = "Git Log Line";
        }
        {
          key = "<leader>gs";
          action.__raw = gitPicker "git_status";
          options.desc = "Git Status";
        }
        {
          key = "<leader>gS";
          action.__raw = gitPicker "git_stash";
          options.desc = "Git Stash";
        }
        {
          key = "<leader>gd";
          action.__raw = gitPicker "git_diff";
          options.desc = "Git Diff (Hunks)";
        }
        {
          key = "<leader>gf";
          action.__raw = gitPicker "git_log_file";
          options.desc = "Git Log File";
        }

        # ── gh (GitHub CLI) ──
        {
          key = "<leader>gi";
          action.__raw = gitPicker "gh_issue";
          options.desc = "GitHub Issues (open)";
        }
        {
          key = "<leader>gI";
          action.__raw = ''function() Snacks.picker.gh_issue({ state = "all", cwd = require("nixvim.root").git() }) end'';
          options.desc = "GitHub Issues (all)";
        }
        {
          key = "<leader>gp";
          action.__raw = gitPicker "gh_pr";
          options.desc = "GitHub Pull Requests (open)";
        }
        {
          key = "<leader>gP";
          action.__raw = ''function() Snacks.picker.gh_pr({ state = "all", cwd = require("nixvim.root").git() }) end'';
          options.desc = "GitHub Pull Requests (all)";
        }

        # ── Grep ──
        {
          key = "<leader>sb";
          action.__raw = "function() Snacks.picker.lines() end";
          options.desc = "Buffer Lines";
        }
        {
          key = "<leader>sB";
          action.__raw = "function() Snacks.picker.grep_buffers() end";
          options.desc = "Grep Open Buffers";
        }
        {
          key = "<leader>sg";
          action.__raw = projectPicker "grep";
          options.desc = "Grep (Root Dir)";
        }
        {
          key = "<leader>sG";
          action.__raw = "function() Snacks.picker.grep({ cwd = vim.fn.getcwd() }) end";
          options.desc = "Grep (cwd)";
        }
        {
          key = "<leader>sw";
          mode = ["n" "x"]; # 同时用于 normal 和 visual 模式
          action.__raw = projectPicker "grep_word";
          options.desc = "Visual selection or word (Root Dir)";
        }
        {
          key = "<leader>sW";
          mode = ["n" "x"];
          action.__raw = "function() Snacks.picker.grep_word({ cwd = vim.fn.getcwd() }) end";
          options.desc = "Visual selection or word (cwd)";
        }

        # ── search ──
        {
          key = ''<leader>s"'';
          action.__raw = "function() Snacks.picker.registers() end";
          options.desc = "Registers";
        }
        {
          key = "<leader>s/";
          action.__raw = "function() Snacks.picker.search_history() end";
          options.desc = "Search History";
        }
        {
          key = "<leader>sa";
          action.__raw = "function() Snacks.picker.autocmds() end";
          options.desc = "Autocmds";
        }
        # "<leader>sb" 上面已有，不必重复
        {
          key = "<leader>sc";
          action.__raw = "function() Snacks.picker.command_history() end";
          options.desc = "Command History";
        }
        {
          key = "<leader>sC";
          action.__raw = "function() Snacks.picker.commands() end";
          options.desc = "Commands";
        }
        {
          key = "<leader>sd";
          action.__raw = "function() Snacks.picker.diagnostics() end";
          options.desc = "Diagnostics";
        }
        {
          key = "<leader>sD";
          action.__raw = "function() Snacks.picker.diagnostics_buffer() end";
          options.desc = "Buffer Diagnostics";
        }
        {
          key = "<leader>sh";
          action.__raw = "function() Snacks.picker.help() end";
          options.desc = "Help Pages";
        }
        {
          key = "<leader>sH";
          action.__raw = "function() Snacks.picker.highlights() end";
          options.desc = "Highlights";
        }
        {
          key = "<leader>si";
          action.__raw = "function() Snacks.picker.icons() end";
          options.desc = "Icons";
        }
        {
          key = "<leader>sj";
          action.__raw = "function() Snacks.picker.jumps() end";
          options.desc = "Jumps";
        }
        {
          key = "<leader>sk";
          action.__raw = "function() Snacks.picker.keymaps() end";
          options.desc = "Keymaps";
        }
        {
          key = "<leader>sl";
          action.__raw = "function() Snacks.picker.loclist() end";
          options.desc = "Location List";
        }
        {
          key = "<leader>sm";
          action.__raw = "function() Snacks.picker.marks() end";
          options.desc = "Marks";
        }
        {
          key = "<leader>sM";
          action.__raw = "function() Snacks.picker.man() end";
          options.desc = "Man Pages";
        }
        {
          key = "<leader>sq";
          action.__raw = "function() Snacks.picker.qflist() end";
          options.desc = "Quickfix List";
        }
        {
          key = "<leader>sR";
          action.__raw = "function() Snacks.picker.resume() end";
          options.desc = "Resume";
        }
        {
          key = "<leader>su";
          action.__raw = "function() Snacks.picker.undo() end";
          options.desc = "Undo History";
        }
        {
          key = "<leader>uC";
          action.__raw = "function() Snacks.picker.colorschemes() end";
          options.desc = "Colorschemes";
        }

        # ── LSP ──
        {
          key = "<leader>gg";
          action.__raw = ''function() Snacks.lazygit({ cwd = require("nixvim.root").git() }) end'';
          options.desc = "LazyGit (Git Root)";
        }
        {
          key = "gD";
          action.__raw = "function() Snacks.picker.lsp_declarations() end";
          options.desc = "Goto Declaration";
        }
        {
          key = "gr";
          action.__raw = "function() Snacks.picker.lsp_references() end";
          options = {
            nowait = true;
            desc = "References";
          };
        }
        {
          key = "gI";
          action.__raw = "function() Snacks.picker.lsp_implementations() end";
          options.desc = "Goto Implementation";
        }
        {
          key = "gy";
          action.__raw = "function() Snacks.picker.lsp_type_definitions() end";
          options.desc = "Goto T[y]pe Definition";
        }
        {
          key = "gai";
          action.__raw = "function() Snacks.picker.lsp_incoming_calls() end";
          options.desc = "C[a]lls Incoming";
        }
        {
          key = "gao";
          action.__raw = "function() Snacks.picker.lsp_outgoing_calls() end";
          options.desc = "C[a]lls Outgoing";
        }
        {
          key = "<leader>ss";
          action.__raw = "function() Snacks.picker.lsp_symbols() end";
          options.desc = "LSP Symbols";
        }
        {
          key = "<leader>sS";
          action.__raw = "function() Snacks.picker.lsp_workspace_symbols() end";
          options.desc = "LSP Workspace Symbols";
        }
      ];
    };
  };
}
