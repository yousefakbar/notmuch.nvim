local parts = require("notmuch.attach.parts")
vim.keymap.set("n", "q", "<Cmd>bwipeout<CR>", { buffer = true, desc = "Close attachment list" })
vim.keymap.set("n", "v", parts.view_attachment_part, {
  buffer = true,
  desc = "Preview selected MIME part",
})
vim.keymap.set("n", "o", parts.open_attachment_part, {
  buffer = true,
  desc = "Open selected MIME part externally",
})
vim.keymap.set("n", "s", function()
  require("notmuch.attach.parts").save_attachment_part(nil, true)
end, { buffer = true, desc = "Save selected MIME part" })

require("notmuch.help").attach(0, "Attachments")
