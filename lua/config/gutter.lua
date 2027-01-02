-- The strip left of the code (built-in 'statuscolumn'), in fixed columns:
--
--   | git | diagnostics | line number | code
--
-- Each column keeps its place even when it's empty. Breakpoints, and any other plugin's
-- signs, share the diagnostics column; the sign with the highest priority is shown.
local M = {}

local blank = '  ' -- signs are always two cells wide

---A sign as a statuscolumn string, or blank space if there isn't one.
local function cell(sign)
  if not sign then return blank end
  local text = sign.sign_text:gsub('%%', '%%%%')
  return ('%%#%s#%s%%*'):format(sign.sign_hl_group or 'SignColumn', text)
end

---Neovim calls this for every screen line it draws.
function M.render()
  local win = vim.g.statusline_winid
  local buf = vim.api.nvim_win_get_buf(win)
  local wo = vim.wo[win]
  local number = (wo.number or wo.relativenumber) and '%l ' or ''

  -- Help, side panels, terminals and so on keep Neovim's usual layout.
  if vim.bo[buf].buftype ~= '' or wo.signcolumn == 'no' then return '%C%s' .. number end

  -- Wrapped and virtual lines get no signs.
  if vim.v.virtnum ~= 0 then return '%C' .. blank .. blank .. number end

  local git, other
  local row = vim.v.lnum - 1
  local marks = vim.api.nvim_buf_get_extmarks(buf, -1, { row, 0 }, { row, -1 }, { type = 'sign', details = true })
  for _, mark in ipairs(marks) do
    local sign = mark[4]
    if sign.sign_text then
      if vim.startswith(sign.sign_hl_group or '', 'GitSigns') then
        if not git or sign.priority > git.priority then git = sign end
      elseif not other or sign.priority > other.priority then
        other = sign
      end
    end
  end
  return '%C' .. cell(git) .. cell(other) .. number
end

vim.o.statuscolumn = "%!v:lua.require'config.gutter'.render()"

return M
