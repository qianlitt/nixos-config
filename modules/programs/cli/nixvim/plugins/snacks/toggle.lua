local toggle = Snacks.toggle
toggle.option("spell", { name = "Spelling" }):map("<leader>us")
toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
toggle.line_number():map("<leader>ul")
toggle.option("conceallevel", { off = 0, on = 2, name = "Conceal Level" }):map("<leader>uc")
toggle
  .option("background", { global = true, off = "light", on = "dark", name = "Dark Background" })
  :map("<leader>ub")
toggle.diagnostics():map("<leader>ud")
toggle.inlay_hints():map("<leader>uh")
toggle.treesitter():map("<leader>uT")
toggle.dim():map("<leader>uD")
toggle.animate():map("<leader>ua")
toggle.scroll():map("<leader>uS")
toggle.zen():map("<leader>uz")
toggle.zoom():map("<leader>wm"):map("<leader>uZ")

toggle.indent():map("<leader>ug")

toggle
  .new({
    name = "Auto Format (Global)",
    get = function()
      return vim.g.autoformat == true
    end,
    set = function(state)
      vim.g.autoformat = state
      vim.b.autoformat = nil
    end,
  })
  :map("<leader>uf")

toggle
  .new({
    name = "Auto Format (Buffer)",
    get = function()
      return vim.b.autoformat == true or (vim.b.autoformat == nil and vim.g.autoformat == true)
    end,
    set = function(state)
      if state == (vim.g.autoformat == true) then
        vim.b.autoformat = nil
      else
        vim.b.autoformat = state
      end
    end,
  })
  :map("<leader>uF")

-- Keep Bufferline's automatic visibility until the first manual override.
toggle
  .new({
    name = "Tabline",
    get = function()
      return vim.o.showtabline ~= 0
    end,
    set = function(state)
      require("bufferline.config").options.auto_toggle_bufferline = false
      vim.o.showtabline = state and 2 or 0
    end,
  })
  :map("<leader>uA")
