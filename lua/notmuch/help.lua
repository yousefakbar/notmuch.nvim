--- Display the live, described keymaps of a Notmuch buffer.
local H = {}
local api = vim.api

local function mapping_rows(buf)
  local rows, normal = {}, {}
  for _, mode in ipairs({ "n", "x" }) do
    for _, map in ipairs(api.nvim_buf_get_keymap(buf, mode)) do
      if map.desc and map.desc:find("%S") then
        local normal_row = normal[map.lhs]
        if mode == "x" and normal_row and normal_row.desc == map.desc then
          normal_row.also_visual = true
        else
          local row = { lhs = map.lhs, desc = map.desc, mode = mode }
          rows[#rows + 1] = row
          if mode == "n" then
            normal[map.lhs] = row
          end
        end
      end
    end
  end

  table.sort(rows, function(a, b)
    if a.lhs == b.lhs then
      return a.mode < b.mode
    end
    return a.lhs < b.lhs
  end)
  return rows
end

local function format_rows(rows)
  local key_width = 0
  for _, row in ipairs(rows) do
    key_width = math.max(key_width, vim.fn.strdisplaywidth(row.lhs))
  end

  local lines = {}
  for _, row in ipairs(rows) do
    local padding = string.rep(" ", key_width - vim.fn.strdisplaywidth(row.lhs) + 2)
    local mode = row.also_visual and " [also visual]" or (row.mode == "x" and " [visual]" or "")
    local desc = row.desc:gsub("%c", " ")
    lines[#lines + 1] = " " .. row.lhs .. padding .. desc .. mode
  end
  return lines
end

local function open_help(source, title)
  local lines = format_rows(mapping_rows(source))
  local heading = " Notmuch · " .. title .. " "
  local footer = " q / Esc Close "
  local width = math.max(vim.fn.strdisplaywidth(heading), vim.fn.strdisplaywidth(footer))
  for _, line in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(line) + 1)
  end
  width = math.max(1, math.min(width, 80, vim.o.columns - 4))
  local height = 0
  for _, line in ipairs(lines) do
    height = height + math.max(1, math.ceil(vim.fn.strdisplaywidth(line) / width))
  end
  height = math.max(1, math.min(height, vim.o.lines - vim.o.cmdheight - 4))

  local buf = api.nvim_create_buf(false, true)
  api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"

  local win = api.nvim_open_win(buf, true, {
    relative = "editor",
    row = math.max(0, math.floor((vim.o.lines - vim.o.cmdheight - height - 2) / 2)),
    col = math.max(0, math.floor((vim.o.columns - width - 2) / 2)),
    width = width,
    height = height,
    style = "minimal",
    border = "rounded",
    title = heading,
    footer = footer,
    footer_pos = "right",
  })
  vim.wo[win].wrap = true
  for _, key in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", key, function()
      api.nvim_win_close(win, false)
    end, { buffer = buf, desc = "Close keymap help" })
  end
end

--- Bind Normal-mode `g?` in a Notmuch buffer. Read its mappings when invoked.
---@param buf integer Source buffer (0 means the current buffer at attach time).
---@param title string Name of the source view, e.g. "Search results".
function H.attach(buf, title)
  buf = buf == 0 and api.nvim_get_current_buf() or buf
  vim.keymap.set("n", "g?", function()
    open_help(buf, title)
  end, { buffer = buf, desc = "Show buffer keymaps" })
end

return H
