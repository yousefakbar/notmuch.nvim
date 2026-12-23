local M = {}

local BREW_TIMEOUT_MS = 3000

local function homebrew_library_path()
  local brew = vim.fn.exepath("brew")
  if brew == "" then
    return nil
  end

  local ok, result = pcall(function()
    return vim.system({ brew, "--prefix", "notmuch" }, { text = true }):wait(BREW_TIMEOUT_MS)
  end)
  if not ok or result.code ~= 0 then
    return nil
  end

  local prefix = vim.trim(result.stdout or "")
  if prefix:sub(1, 1) == "/" and not prefix:find("[\r\n]") then
    return vim.fs.joinpath(prefix, "lib", "libnotmuch.dylib")
  end
end

---Load libnotmuch using the system loader, with a Homebrew fallback on macOS.
---@param ffi table
---@return userdata library
function M.load(ffi)
  local ok, library_or_error = pcall(ffi.load, "notmuch")
  if ok then
    return library_or_error
  end

  if ffi.os == "OSX" then
    local path = homebrew_library_path()
    if path then
      local loaded, fallback = pcall(ffi.load, path)
      if loaded then
        return fallback
      end
      error(("%s\nHomebrew fallback (%s): %s"):format(library_or_error, path, fallback), 0)
    end
  end

  error(library_or_error, 0)
end

return M
