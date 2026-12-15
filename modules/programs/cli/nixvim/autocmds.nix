{
  flake.modules.homeManager."nixvim.base" = {
    programs.nixvim = {
      autoGroups.nixvim_base.clear = true;
      autoCmd = map (cmd: cmd // {group = "nixvim_base";}) [
        {
          event = ["FocusGained" "TermClose" "TermLeave"];
          command = "checktime";
          desc = "Check for external file changes";
        }
        {
          event = "TextYankPost";
          callback.__raw = "function() vim.hl.on_yank() end";
          desc = "Highlight yanked text";
        }
        {
          event = "VimResized";
          callback.__raw = ''
            function()
              local current = vim.api.nvim_get_current_tabpage()
              vim.cmd("tabdo wincmd =")
              vim.api.nvim_set_current_tabpage(current)
            end
          '';
          desc = "Equalize splits across tabs";
        }
        {
          event = "BufReadPost";
          callback.__raw = ''
            function(event)
              local buf = event.buf
              if buf ~= vim.api.nvim_get_current_buf() or vim.bo[buf].buftype ~= "" or vim.bo[buf].filetype == "gitcommit"
                  or vim.b[buf].restored_cursor or vim.fn.line(".") ~= 1 then
                return
              end
              vim.b[buf].restored_cursor = true
              local mark = vim.api.nvim_buf_get_mark(buf, '"')
              if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(buf) then
                vim.api.nvim_win_set_cursor(0, mark)
              end
            end
          '';
          desc = "Restore the last cursor position";
        }
        {
          event = "FileType";
          pattern = ["checkhealth" "gitsigns-blame" "help" "lspinfo" "man" "qf" "startuptime"];
          callback.__raw = ''
            function(event)
              vim.bo[event.buf].buflisted = false
              vim.keymap.set("n", "q", "<cmd>close<cr>", {
                buffer = event.buf, silent = true, desc = "Close Window",
              })
            end
          '';
          desc = "Close temporary windows with q";
        }
        {
          event = "FileType";
          pattern = ["text" "plaintex" "typst" "gitcommit" "markdown"];
          command = "setlocal wrap";
          desc = "Wrap prose at word boundaries";
        }
        {
          event = "FileType";
          pattern = ["json" "jsonc" "json5"];
          command = "setlocal conceallevel=0";
          desc = "Show JSON quotes";
        }
        {
          event = "BufWritePre";
          callback.__raw = ''
            function(event)
              if vim.bo[event.buf].buftype ~= "" or event.match:match("^%a[%w+.-]*://") then
                return
              end
              local path = vim.uv.fs_realpath(event.match) or event.match
              local dir = vim.fs.dirname(path)
              if dir and vim.fn.isdirectory(dir) == 0 then
                vim.fn.mkdir(dir, "p")
              end
            end
          '';
          desc = "Create parent directories before writing";
        }
      ];
    };
  };
}
