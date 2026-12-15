local M = {}
local markers =
  { ".git", ".svn", "lua", "flake.nix", "package.json", "Cargo.toml", "pyproject.toml", "go.mod" }

-- Resolve existing ancestors too, so new files under symlinks match LSP paths.
local function realpath(path)
  local resolved = vim.uv.fs_realpath(path)
  if resolved then
    return resolved
  end
  local parent = vim.fs.dirname(path)
  if not parent or parent == path then
    return path
  end
  return vim.fs.joinpath(realpath(parent), vim.fs.basename(path))
end

local function lsp_root(buf, path)
  local best
  local function consider(dir)
    if not dir or dir == "" then
      return
    end
    dir = realpath(dir)
    if (not best or #dir > #best) and vim.fs.relpath(dir, path) then
      best = dir
    end
  end

  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    if client.name ~= "copilot" then
      consider(client.root_dir)
      for _, folder in ipairs(client.workspace_folders or {}) do
        if vim.startswith(folder.uri, "file:") then
          consider(vim.uri_to_fname(folder.uri))
        end
      end
    end
  end
  return best
end

local function bufpath(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  if path ~= "" and vim.bo[buf].buftype == "" and not path:match("^%a[%w+.-]*://") then
    return realpath(path)
  end
end

-- Resolve on demand: LSP workspaces, buffer names and window-local cwd can change.
function M.get(buf)
  buf = buf or 0
  local cwd = vim.fn.getcwd()
  local path = bufpath(buf)
  if not path then
    return cwd, "cwd"
  end
  local root = lsp_root(buf, path)
  if root then
    return root, "LSP"
  end
  root = vim.fs.root(path, { markers })
  if root then
    return root, "marker"
  end
  return cwd, "cwd"
end

function M.git()
  local path = bufpath(0) or vim.fn.getcwd()
  return vim.fs.root(path, ".git") or M.get()
end

return M
