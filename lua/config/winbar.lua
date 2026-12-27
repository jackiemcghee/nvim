-- A Doom-style header line (built-in 'winbar') at the top of each file window:
--
--   <icon> lua › config › statusline.lua ●
--
-- Shows the file's icon and project-relative path, with a dot when it has unsaved
-- changes. The window you're in is bright; the others are dimmed. Only real file
-- windows get one: Oil, Telescope, terminals, help, floats and so on stay clean.
local M = {}

local sl = require('config.statusline')
local p, icons = sl.palette, sl.icons

-- Uses the statusline's colour tokens, so it follows the colour scheme too.
-- (Its ColorScheme handler runs after the statusline's, which refreshes the tokens.)
function M.set_highlights()
  local set = function(name, opts) vim.api.nvim_set_hl(0, name, opts) end
  set('WinBar', { fg = p.text, bg = p.base })
  set('WinBarNC', { fg = p.subtle, bg = p.base })
  set('DoomWinbarDir', { fg = p.muted, bg = p.base })
  set('DoomWinbarSep', { fg = p.border, bg = p.base })
  set('DoomWinbarFile', { fg = p.text, bg = p.base, bold = true })
  set('DoomWinbarModified', { fg = p.modified, bg = p.base, bold = true })
  set('DoomWinbarInactive', { fg = p.subtle, bg = p.base })
end

local function esc(s) return (s:gsub('%%', '%%%%')) end

function M.render()
  local win = vim.g.statusline_winid or vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local name = vim.api.nvim_buf_get_name(buf)
  if name == '' then return '' end
  local active = tonumber(vim.g.actual_curwin) == win

  local rel = vim.fn.fnamemodify(name, ':~:.')
  local parts = vim.split(rel, '/', { plain = true, trimempty = true })
  local file = table.remove(parts)
  local sep = ' %#DoomWinbarSep#' .. icons.separator .. ' '
  local dir_hl = active and '%#DoomWinbarDir#' or '%#DoomWinbarInactive#'

  local out = { ' ' }
  if active then table.insert(out, sl.file_icon(name, p.base)) end
  for _, dir in ipairs(parts) do
    table.insert(out, dir_hl .. esc(dir) .. sep)
  end
  table.insert(out, (active and '%#DoomWinbarFile#' or '%#DoomWinbarInactive#') .. esc(file))
  if vim.bo[buf].modified then
    table.insert(out, ' %#DoomWinbarModified#' .. icons.modified)
  end
  return table.concat(out)
end

local EXPR = "%{%v:lua.require'config.winbar'.render()%}"

-- Turn the winbar on for normal file windows only, so other windows don't lose a line.
local function update(win)
  if not vim.api.nvim_win_is_valid(win) then return end
  local buf = vim.api.nvim_win_get_buf(win)
  local is_file = vim.bo[buf].buftype == ''
    and vim.api.nvim_buf_get_name(buf) ~= ''
    and vim.api.nvim_win_get_config(win).relative == '' -- not a floating window
    and not vim.wo[win].diff -- Diffview has its own headers
  local want = is_file and EXPR or ''
  if vim.wo[win].winbar ~= want then vim.wo[win].winbar = want end
end

M.set_highlights()

local group = vim.api.nvim_create_augroup('user_winbar', { clear = true })
vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = M.set_highlights })
vim.api.nvim_create_autocmd({ 'BufWinEnter', 'WinEnter', 'BufFilePost', 'OptionSet' }, {
  group = group,
  callback = function(ev)
    if ev.event == 'OptionSet' and ev.match ~= 'diff' and ev.match ~= 'buftype' then return end
    update(vim.api.nvim_get_current_win())
  end,
})

return M
