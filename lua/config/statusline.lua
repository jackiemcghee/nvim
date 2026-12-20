-- A Doom-modeline-style statusline, built on the built-in 'statusline' option.
--
--   ▌ NOR   ● <icon> l/config/statusline.lua  <branch> main +3 ~1
--                      ...  <err> 2 <warn> 1  lua_ls  lua   12:4 45% 
--
-- Left:  a mode-coloured bar and mode block, buffer state, file icon and a
--        project-relative path (folders shortened like Doom's "auto" style), Git branch
--        and changed-line counts.
-- Right: diagnostics, LSP servers (or their progress), filetype, encoding/line endings
--        when they're unusual, and a mode-coloured position block.
--
-- Colours come from the Everforest palette below and follow the current mode.
-- Icons need a Nerd Font; with vim.g.have_nerd_font = false it falls back to plain text.
local M = {}

local nerd = vim.g.have_nerd_font

-- Everforest dark, medium contrast (https://github.com/sainnhe/everforest).
M.palette = {
  bg_dim = '#232a2e', bg0 = '#2d353b', bg1 = '#343f44', bg2 = '#3d484d', bg3 = '#475258',
  fg = '#d3c6aa', grey0 = '#7a8478', grey1 = '#859289', grey2 = '#9da9a0',
  red = '#e67e80', orange = '#e69875', yellow = '#dbbc7f', green = '#a7c080',
  aqua = '#83c092', blue = '#7fbbb3', purple = '#d699b6',
}
local p = M.palette

M.icons = {
  bar = '▌',
  modified = '●',
  readonly = nerd and '\u{f023}' or 'RO',
  branch = nerd and '\u{e0a0}' or 'git:',
  error = nerd and '\u{f057}' or 'E',
  warn = nerd and '\u{f071}' or 'W',
  info = nerd and '\u{f05a}' or 'I',
  hint = nerd and '\u{f0335}' or 'H',
  separator = nerd and '\u{f105}' or '>',
}
local icons = M.icons

-- Three-letter label and colour for each mode (first letter of nvim_get_mode().mode).
local modes = {
  n = { 'NOR', 'green' }, i = { 'INS', 'blue' }, v = { 'VIS', 'purple' },
  V = { 'VLN', 'purple' }, ['\22'] = { 'VBL', 'purple' }, s = { 'SEL', 'purple' },
  S = { 'SLN', 'purple' }, R = { 'REP', 'red' }, c = { 'COM', 'yellow' },
  t = { 'TRM', 'aqua' }, r = { 'PRO', 'yellow' }, ['!'] = { 'SHL', 'aqua' },
}

---Define the statusline's highlight groups. Re-run whenever the colour scheme loads.
function M.set_highlights()
  local set = function(name, opts) vim.api.nvim_set_hl(0, name, opts) end
  set('StatusLine', { fg = p.fg, bg = p.bg1 })
  set('StatusLineNC', { fg = p.grey1, bg = p.bg1 })
  set('DoomText', { fg = p.fg, bg = p.bg1 })
  set('DoomDim', { fg = p.grey1, bg = p.bg1 })
  set('DoomFile', { fg = p.fg, bg = p.bg1, bold = true })
  set('DoomFileModified', { fg = p.orange, bg = p.bg1, bold = true })
  set('DoomReadonly', { fg = p.red, bg = p.bg1 })
  set('DoomBranch', { fg = p.purple, bg = p.bg1, bold = true })
  set('DoomAdded', { fg = p.green, bg = p.bg1 })
  set('DoomChanged', { fg = p.yellow, bg = p.bg1 })
  set('DoomRemoved', { fg = p.red, bg = p.bg1 })
  set('DoomError', { fg = p.red, bg = p.bg1 })
  set('DoomWarn', { fg = p.yellow, bg = p.bg1 })
  set('DoomInfo', { fg = p.blue, bg = p.bg1 })
  set('DoomHint', { fg = p.aqua, bg = p.bg1 })
  -- One bar and block group per mode colour.
  for _, colour in ipairs({ 'green', 'blue', 'purple', 'red', 'yellow', 'aqua' }) do
    set('DoomBar_' .. colour, { fg = p[colour], bg = p.bg1 })
    set('DoomPill_' .. colour, { fg = p.bg0, bg = p[colour], bold = true })
  end
  M.icon_groups = {} -- rebuilt on demand by M.icon_hl()
end

---A copy of an icon's highlight group (from mini.icons) on the bar's background.
---@param group string source group, e.g. 'MiniIconsAzure'
---@param bg string background colour
function M.icon_hl(group, bg)
  M.icon_groups = M.icon_groups or {}
  local key = group .. bg
  if not M.icon_groups[key] then
    local name = 'DoomIcon_' .. group .. '_' .. bg:gsub('#', '')
    local src = vim.api.nvim_get_hl(0, { name = group, link = false })
    vim.api.nvim_set_hl(0, name, { fg = src.fg or p.fg, bg = bg })
    M.icon_groups[key] = name
  end
  return M.icon_groups[key]
end

---File icon for a buffer name as a statusline/winbar string, or '' without mini.icons.
function M.file_icon(name, bg)
  if not (nerd and _G.MiniIcons) then return '' end
  local ok, icon, group = pcall(MiniIcons.get, 'file', name)
  if not ok then return '' end
  return ('%%#%s#%s '):format(M.icon_hl(group, bg), icon)
end

---Project-relative path with folders shortened, e.g. lua/config/x.lua -> l/c/x.lua.
function M.short_path(name)
  local rel = vim.fn.fnamemodify(name, ':~:.')
  local dir, file = vim.fn.fnamemodify(rel, ':h'), vim.fn.fnamemodify(rel, ':t')
  if dir == '.' or dir == '' then return file end
  return vim.fn.pathshorten(dir) .. '/' .. file
end

-- Escape '%' so file names can't be read as statusline codes.
local function esc(s) return (s:gsub('%%', '%%%%')) end

-- A solid block of mode colour with the text inside.
local function pill(text, colour)
  return ('%%#DoomPill_%s# %s %%*'):format(colour, text)
end

local function buffer_info(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  local bo = vim.bo[buf]
  if name == '' then return '%#DoomDim#[No Name]' end

  local parts = {}
  if bo.readonly or not bo.modifiable then
    table.insert(parts, '%#DoomReadonly#' .. icons.readonly .. ' ')
  elseif bo.modified then
    table.insert(parts, '%#DoomFileModified#' .. icons.modified .. ' ')
  end
  table.insert(parts, M.file_icon(name, p.bg1))
  table.insert(parts, (bo.modified and '%#DoomFileModified#' or '%#DoomFile#') .. esc(M.short_path(name)))
  return table.concat(parts)
end

local function git(buf)
  local head = vim.b[buf].gitsigns_head
  if not head or head == '' then return '' end
  local out = { '%#DoomBranch#' .. icons.branch .. ' ' .. esc(head) }
  local d = vim.b[buf].gitsigns_status_dict or {}
  if (d.added or 0) > 0 then table.insert(out, '%#DoomAdded#+' .. d.added) end
  if (d.changed or 0) > 0 then table.insert(out, '%#DoomChanged#~' .. d.changed) end
  if (d.removed or 0) > 0 then table.insert(out, '%#DoomRemoved#-' .. d.removed) end
  return table.concat(out, ' ')
end

local function diagnostics(buf)
  local counts = vim.diagnostic.count(buf)
  local sev = vim.diagnostic.severity
  local out = {}
  for _, item in ipairs({
    { sev.ERROR, icons.error, 'DoomError' },
    { sev.WARN, icons.warn, 'DoomWarn' },
    { sev.INFO, icons.info, 'DoomInfo' },
    { sev.HINT, icons.hint, 'DoomHint' },
  }) do
    local n = counts[item[1]]
    if n and n > 0 then table.insert(out, ('%%#%s#%s %d'):format(item[3], item[2], n)) end
  end
  return table.concat(out, ' ')
end

local function lsp(buf)
  local progress = vim.lsp.status()
  if progress ~= '' then
    return '%#DoomDim#' .. esc(progress:sub(1, 40))
  end
  local names = vim.tbl_map(function(c) return c.name end, vim.lsp.get_clients({ bufnr = buf }))
  if #names == 0 then return '' end
  return '%#DoomDim#' .. table.concat(names, ' ')
end

-- Encoding and line endings, only when they differ from utf-8 / unix (like Doom).
local function encoding(buf)
  local bo = vim.bo[buf]
  local out = {}
  local enc = bo.fileencoding ~= '' and bo.fileencoding or vim.o.encoding
  if enc ~= 'utf-8' then table.insert(out, enc:upper()) end
  if bo.fileformat ~= 'unix' then table.insert(out, bo.fileformat:upper()) end
  return #out > 0 and ('%#DoomDim#' .. table.concat(out, ' ')) or ''
end

---Join non-empty segments with spacing.
local function join(segments)
  return table.concat(vim.tbl_filter(function(s) return s ~= '' end, segments), '  ')
end

function M.render()
  local win = vim.g.statusline_winid or 0
  local buf = vim.api.nvim_win_get_buf(win)
  local mode = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or modes.n
  local colour = mode[2]

  local left = join({
    '%#DoomBar_' .. colour .. '#' .. icons.bar .. pill(mode[1], colour),
    buffer_info(buf),
    git(buf),
  })
  local right = join({
    diagnostics(buf),
    lsp(buf),
    vim.bo[buf].filetype ~= '' and ('%#DoomDim#' .. vim.bo[buf].filetype) or '',
    encoding(buf),
    pill('%l:%c %P', colour) .. ' ',
  })
  return left .. '%#DoomText#%=' .. right
end

M.set_highlights()
vim.o.statusline = "%!v:lua.require'config.statusline'.render()"

local group = vim.api.nvim_create_augroup('user_statusline', { clear = true })
vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = M.set_highlights })
-- Redraw when LSP progress, diagnostics or Git status change.
vim.api.nvim_create_autocmd({ 'LspProgress', 'DiagnosticChanged' }, {
  group = group,
  callback = function() vim.cmd.redrawstatus() end,
})
vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'GitSignsUpdate',
  callback = function() vim.cmd.redrawstatus() end,
})

return M
