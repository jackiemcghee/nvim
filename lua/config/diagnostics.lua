-- How errors and warnings are shown (built-in vim.diagnostic).
local sev = vim.diagnostic.severity
local nerd = vim.g.have_nerd_font

vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  -- Message at the end of the line, like JetBrains' inspections.
  virtual_text = { spacing = 4, source = 'if_many', prefix = '●' },
  float = { source = 'if_many' },
  signs = {
    text = {
      [sev.ERROR] = nerd and ' ' or 'E',
      [sev.WARN] = nerd and ' ' or 'W',
      [sev.INFO] = nerd and ' ' or 'I',
      [sev.HINT] = nerd and '󰌵 ' or 'H',
    },
  },
  jump = { on_jump = function(_, bufnr) vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor' }) end },
})
