-- How errors and warnings are shown (built-in vim.diagnostic).
local sev = vim.diagnostic.severity
local icons = require('config.statusline').icons -- same symbols as the statusline

local M = {}

---Show diagnostics in a box. Neovim can make the box a line too short when it wraps
---at whole words ('linebreak'), hiding the end of the message, so fit it to the text.
function M.show(opts)
  local _, win = vim.diagnostic.open_float(opts)
  if not win or not vim.api.nvim_win_is_valid(win) then return end
  local needed = vim.api.nvim_win_text_height(win, {}).all
  if needed > vim.api.nvim_win_get_height(win) then
    vim.api.nvim_win_set_height(win, math.min(needed, math.floor(vim.o.lines / 2)))
  end
end

vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  -- No message at the end of the line: long ones run off the edge of the window.
  -- <leader>cd or ]d / [d shows it in a box instead; <leader>tv brings the inline text back.
  virtual_text = false,
  -- Long messages wrap inside the box.
  float = { source = 'if_many', max_width = 80 },
  -- The worst problem on each line, marked in the sign column.
  signs = {
    text = {
      [sev.ERROR] = icons.error,
      [sev.WARN] = icons.warn,
      [sev.INFO] = icons.info,
      [sev.HINT] = icons.hint,
    },
  },
  jump = { on_jump = function(_, bufnr) M.show({ bufnr = bufnr, scope = 'cursor' }) end },
})

return M
