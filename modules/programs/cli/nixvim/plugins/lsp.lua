local M = {}

-- Recompute the union of capabilities when clients attach or detach.
local installed = {}
function M.update(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    installed[buf] = nil
    return
  end
  local clients = vim.lsp.get_clients({ bufnr = buf })
  local keys = installed[buf] or {}
  local function map(method, key, fn, desc, mode)
    local supported = vim.iter(clients):any(function(client)
      return client:supports_method(method, buf)
    end)
    if supported and not keys[key] then
      vim.keymap.set(mode or "n", key, fn, { buffer = buf, desc = desc, silent = true })
      keys[key] = true
    elseif not supported and keys[key] then
      pcall(vim.keymap.del, mode or "n", key, { buffer = buf })
      keys[key] = nil
    end
  end
  local function pick(method, key, source, desc)
    map("textDocument/" .. method, key, function()
      Snacks.picker[source]()
    end, desc)
  end
  pick("definition", "gd", "lsp_definitions", "Goto Definition")
  pick("declaration", "gD", "lsp_declarations", "Goto Declaration")
  pick("references", "grr", "lsp_references", "References")
  pick("implementation", "gI", "lsp_implementations", "Goto Implementation")
  pick("typeDefinition", "gy", "lsp_type_definitions", "Goto Type Definition")
  pick("prepareCallHierarchy", "gai", "lsp_incoming_calls", "Incoming Calls")
  pick("prepareCallHierarchy", "gao", "lsp_outgoing_calls", "Outgoing Calls")
  pick("documentSymbol", "<leader>ss", "lsp_symbols", "Document Symbols")
  map("workspace/symbol", "<leader>sS", function()
    Snacks.picker.lsp_workspace_symbols()
  end, "Workspace Symbols")
  map("textDocument/signatureHelp", "gK", vim.lsp.buf.signature_help, "Signature Help")
  map("textDocument/rename", "<leader>cr", vim.lsp.buf.rename, "Rename Symbol")
  map("textDocument/codeAction", "<leader>ca", vim.lsp.buf.code_action, "Code Action", { "n", "x" })
  map("textDocument/codeAction", "<leader>cA", function()
    vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
  end, "Source Action")
  map("textDocument/codeAction", "<leader>co", function()
    vim.lsp.buf.code_action({
      context = { only = { "source.organizeImports" }, diagnostics = {} },
      apply = true,
    })
  end, "Organize Imports")
  map("textDocument/codeLens", "<leader>cc", vim.lsp.codelens.run, "Run CodeLens")
  map("textDocument/codeLens", "<leader>cC", function()
    vim.lsp.codelens.enable(true, { bufnr = buf })
  end, "Enable CodeLens")
  installed[buf] = next(keys) and keys or nil
end

return M
