local M = {}

function M.eligible(buf)
  local bo = vim.bo[buf]
  return bo.buftype == ""
    and bo.filetype ~= "bigfile"
    and bo.modifiable
    and vim.api.nvim_buf_get_offset(buf, vim.api.nvim_buf_line_count(buf)) <= 1.5 * 1024 * 1024
end

function M.on_save(buf)
  local enabled = vim.b[buf].autoformat
  if enabled == nil then
    enabled = vim.g.autoformat
  end
  if not enabled or not M.eligible(buf) then
    return
  end
  local opts = { timeout_ms = 2000, lsp_format = "fallback" }
  if vim.tbl_contains({ "bash", "sh" }, vim.bo[buf].filetype) then
    opts.formatters = { "shfmt" }
  end
  return opts
end

function M.lint(event)
  local buf = event.buf
  if not M.eligible(buf) then
    return
  end
  vim.api.nvim_buf_call(buf, function()
    local lint = require("lint")
    local names = lint.linters_by_ft[vim.bo[buf].filetype]
    if names then
      lint.try_lint(names, { cwd = require("nixvim.root").get(buf) })
    end
  end)
end

return M
