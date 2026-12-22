local H = dofile("tests/helpers.lua")
local api = vim.api

local function press(key)
  api.nvim_feedkeys(vim.keycode(key), "mx", false)
end

return {
  {
    name = "help shows only described local mappings with Normal and Visual modes",
    run = function()
      local original = api.nvim_get_current_buf()
      local source = api.nvim_create_buf(false, true)
      api.nvim_set_current_buf(source)
      vim.keymap.set({ "n", "x" }, "+", "<Nop>", { buffer = source, desc = "Add tags" })
      vim.keymap.set("n", "a", "<Nop>", { buffer = source, desc = "Normal action" })
      vim.keymap.set("x", "a", "<Nop>", { buffer = source, desc = "Visual action" })
      vim.keymap.set("n", "u", "<Nop>", { buffer = source })
      vim.keymap.set("n", "<F23>", "<Nop>", { desc = "Global action" })
      require("notmuch.help").attach(source, "Search results")

      press("g?")
      local buf = api.nvim_get_current_buf()
      local win = api.nvim_get_current_win()
      local title = api.nvim_win_get_config(win).title
      local lines = H.current_lines()
      local modifiable = vim.bo[buf].modifiable
      local listed = vim.bo[buf].buflisted
      press("q")
      local current = api.nvim_get_current_buf()
      vim.keymap.del("n", "<F23>")
      api.nvim_set_current_buf(original)
      api.nvim_buf_delete(source, { force = true })

      H.contains(title[1][1], "Search results")
      H.same({
        " +   Add tags [also visual]",
        " a   Normal action",
        " a   Visual action [visual]",
        " g?  Show buffer keymaps",
      }, lines)
      H.eq(false, modifiable)
      H.eq(false, listed)
      H.eq(false, api.nvim_buf_is_valid(buf))
      H.eq(source, current)
    end,
  },
  {
    name = "help re-reads temporary keymaps each time it opens",
    run = function()
      local original = api.nvim_get_current_buf()
      local source = api.nvim_create_buf(false, true)
      api.nvim_set_current_buf(source)
      require("notmuch.help").attach(0, "Search results")

      vim.keymap.set("n", "DD", "<Nop>", {
        buffer = source,
        desc = "Permanently purge deleted mail",
      })
      press("g?")
      local armed = H.current_lines()
      press("<Esc>")
      vim.keymap.del("n", "DD", { buffer = source })
      press("g?")
      local disarmed = H.current_lines()
      press("<Esc>")
      api.nvim_set_current_buf(original)
      api.nvim_buf_delete(source, { force = true })

      H.list_contains(armed, " DD  Permanently purge deleted mail")
      H.same({ " g?  Show buffer keymaps" }, disarmed)
    end,
  },
}
