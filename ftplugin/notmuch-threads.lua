vim.opt_local.wrap = false
vim.opt_local.cursorline = true
vim.opt_local.conceallevel = 0

local nm = require("notmuch")
local r = require("notmuch.refresh")
local s = require("notmuch.sync")
local tag = require("notmuch.tag")

vim.api.nvim_buf_create_user_command(0, "DelThread", function(arg)
  tag.delete_threads(arg.line1, arg.line2)
end, {
  range = true,
  force = true,
})
vim.api.nvim_buf_create_user_command(0, "TagAdd", function(arg)
  tag.thread_add_tag(arg.args, arg.line1, arg.line2)
end, {
  complete = require("notmuch.completion").comp_tags,
  range = true,
  nargs = "+",
  force = true,
})
vim.api.nvim_buf_create_user_command(0, "TagRm", function(arg)
  tag.thread_rm_tag(arg.args, arg.line1, arg.line2)
end, {
  complete = require("notmuch.completion").comp_tags,
  range = true,
  nargs = "+",
  force = true,
})
vim.api.nvim_buf_create_user_command(0, "TagToggle", function(arg)
  require("notmuch.tag").thread_toggle_tag(arg.args, arg.line1, arg.line2)
end, {
  complete = require("notmuch.completion").comp_tags,
  range = true,
  nargs = "+",
  force = true,
})

vim.keymap.set("n", "<CR>", nm.show_thread, { buffer = true, desc = "Open thread" })
vim.keymap.set("n", "K", require("notmuch.search").details, {
  buffer = true,
  desc = "Show thread details",
})
vim.api.nvim_buf_create_user_command(0, "NmSearchRedraw", function()
  require("notmuch.search").draw(0, nil, true)
end, { force = true, desc = "Reflow search columns using current configuration" })
vim.keymap.set("n", "r", r.refresh_search_buffer, { buffer = true, desc = "Refresh search" })
vim.keymap.set("n", "q", "<Cmd>bwipeout<CR>", { buffer = true, desc = "Close search results" })
vim.keymap.set("n", "%", s.sync_maildir, { buffer = true, desc = "Sync and reindex mail" })
vim.keymap.set("n", "+", ":TagAdd<Space>", { buffer = true, desc = "Add tags" })
vim.keymap.set("x", "+", ":TagAdd<Space>", { buffer = true, desc = "Add tags" })
vim.keymap.set("n", "-", ":TagRm<Space>", { buffer = true, desc = "Remove tags" })
vim.keymap.set("x", "-", ":TagRm<Space>", { buffer = true, desc = "Remove tags" })
vim.keymap.set("n", "=", ":TagToggle<Space>", { buffer = true, desc = "Toggle tags" })
vim.keymap.set("x", "=", ":TagToggle<Space>", { buffer = true, desc = "Toggle tags" })
vim.keymap.set("n", "a", "<Cmd>TagToggle inbox<CR>j", { buffer = true, desc = "Toggle inbox tag" })
vim.keymap.set("x", "a", ":TagToggle inbox<CR>", { buffer = true, desc = "Toggle inbox tag" })
vim.keymap.set("n", "A", "<Cmd>TagRm inbox unread<CR>j", {
  buffer = true,
  desc = "Remove inbox and unread tags",
})
vim.keymap.set("x", "A", ":TagRm inbox unread<CR>", {
  buffer = true,
  desc = "Remove inbox and unread tags",
})
vim.keymap.set("n", "x", "<Cmd>TagToggle unread<CR>", { buffer = true, desc = "Toggle unread tag" })
vim.keymap.set("x", "x", ":TagToggle unread<CR>", { buffer = true, desc = "Toggle unread tag" })
vim.keymap.set("n", "f", "<Cmd>TagToggle flagged<CR>j", { buffer = true, desc = "Toggle flagged" })
vim.keymap.set("x", "f", ":TagToggle flagged<CR>", { buffer = true, desc = "Toggle flagged" })
vim.keymap.set("n", "C", require("notmuch.send").compose, { buffer = true, desc = "Compose mail" })
vim.keymap.set("n", "dd", "<Cmd>DelThread<CR>", { buffer = true, desc = "Mark thread as deleted" })
vim.keymap.set("x", "d", ":DelThread<CR>", {
  buffer = true,
  desc = "Mark selected threads as deleted",
})
vim.keymap.set("n", "D", require("notmuch.delete").purge_del, {
  buffer = true,
  desc = "Preview deleted mail",
})
vim.keymap.set("n", "o", nm.reverse_sort_threads, { buffer = true, desc = "Reverse sort order" })

require("notmuch.help").attach(0, "Search results")
