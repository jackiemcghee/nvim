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
-- Colours are read from the current colour scheme (see M.tokens below), so they change
-- with it, and they follow the current mode.
-- Icons need a Nerd Font; with vim.g.have_nerd_font = false it falls back to plain text.
local M = {}

local nerd = vim.g.have_nerd_font

-- Colour tokens. Each one is read from the current colour scheme: the first highlight
-- group in the list that sets that attribute ('fg' or 'bg') wins. The hex value is used
-- only if none of them do. The groups are standard ones every modern scheme defines, and
-- the fallbacks are Everforest dark (medium), so it looks the same with Everforest.
M.tokens = {
  -- Surfaces and text
  surface = { { 'StatusLine' }, 'bg', '#3d484d' }, -- statusline background
  base    = { { 'Normal' }, 'bg', 'NONE' }, -- editor background; NONE if the scheme is transparent
  text    = { { 'Normal' }, 'fg', '#d3c6aa' },
  muted   = { { 'Comment' }, 'fg', '#859289' }, -- filetype, LSP names, folders
  subtle  = { { 'LineNr' }, 'fg', '#56635f' }, -- inactive winbar
  border  = { { 'WinSeparator', 'VertSplit' }, 'fg', '#4f585e' }, -- winbar separators

  -- Mode blocks
  mode_normal   = { { 'DiagnosticOk', 'String' }, 'fg', '#a7c080' },
  mode_insert   = { { 'DiagnosticInfo', 'Function' }, 'fg', '#7fbbb3' },
  mode_visual   = { { 'DiagnosticHint', 'Number' }, 'fg', '#d699b6' },
  mode_replace  = { { 'DiagnosticError', 'Error' }, 'fg', '#e67e80' },
  mode_command  = { { 'DiagnosticWarn', 'WarningMsg' }, 'fg', '#dbbc7f' },
  mode_terminal = { { 'Constant' }, 'fg', '#83c092' },

  -- File and Git state
  modified = { { 'Title' }, 'fg', '#e69875' },
  readonly = { { 'DiagnosticError', 'Error' }, 'fg', '#e67e80' },
  branch   = { { 'DiagnosticHint', 'Number' }, 'fg', '#d699b6' },
  added    = { { 'Added', 'GitSignsAdd', 'diffAdded' }, 'fg', '#a7c080' },
  changed  = { { 'Changed', 'GitSignsChange', 'diffChanged' }, 'fg', '#7fbbb3' },
  removed  = { { 'Removed', 'GitSignsDelete', 'diffRemoved' }, 'fg', '#e67e80' },

  -- Diagnostics
  error = { { 'DiagnosticError' }, 'fg', '#e67e80' },
  warn  = { { 'DiagnosticWarn' }, 'fg', '#dbbc7f' },
  info  = { { 'DiagnosticInfo' }, 'fg', '#7fbbb3' },
  hint  = { { 'DiagnosticHint' }, 'fg', '#d699b6' },
}

-- The resolved colours, token name -> '#rrggbb'. Filled by M.refresh_palette().
M.palette = {}
local p = M.palette

---Read one attribute from the first highlight group in `groups` that sets it.
local function colour_from(groups, attr)
  for _, name in ipairs(groups) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    local fg, bg = hl.fg, hl.bg
    if hl.reverse then fg, bg = bg, fg end -- e.g. the default scheme's StatusLine
    local value = attr == 'fg' and fg or bg
    if value then return ('#%06x'):format(value) end
  end
end

---Resolve every token from the current colour scheme.
function M.refresh_palette()
  for name, token in pairs(M.tokens) do
    p[name] = colour_from(token[1], token[2]) or token[3]
  end
end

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
  n = { 'NOR', 'mode_normal' }, i = { 'INS', 'mode_insert' }, v = { 'VIS', 'mode_visual' },
  V = { 'VLN', 'mode_visual' }, ['\22'] = { 'VBL', 'mode_visual' }, s = { 'SEL', 'mode_visual' },
  S = { 'SLN', 'mode_visual' }, R = { 'REP', 'mode_replace' }, c = { 'COM', 'mode_command' },
  t = { 'TRM', 'mode_terminal' }, r = { 'PRO', 'mode_command' }, ['!'] = { 'SHL', 'mode_terminal' },
}

---Re-read the colour scheme and define the statusline's highlight groups.
---Runs at startup and whenever a colour scheme loads.
function M.set_highlights()
  M.refresh_palette()
  local set = function(name, opts) vim.api.nvim_set_hl(0, name, opts) end
  local bg = p.surface
  set('StatusLine', { fg = p.text, bg = bg })
  set('StatusLineNC', { fg = p.muted, bg = bg })
  set('DoomText', { fg = p.text, bg = bg })
  set('DoomDim', { fg = p.muted, bg = bg })
  set('DoomFile', { fg = p.text, bg = bg, bold = true })
  set('DoomFileModified', { fg = p.modified, bg = bg, bold = true })
  set('DoomReadonly', { fg = p.readonly, bg = bg })
  set('DoomBranch', { fg = p.branch, bg = bg, bold = true })
  set('DoomAdded', { fg = p.added, bg = bg })
  set('DoomChanged', { fg = p.changed, bg = bg })
  set('DoomRemoved', { fg = p.removed, bg = bg })
  set('DoomError', { fg = p.error, bg = bg })
  set('DoomWarn', { fg = p.warn, bg = bg })
  set('DoomInfo', { fg = p.info, bg = bg })
  set('DoomHint', { fg = p.hint, bg = bg })
  -- A bar and block group per mode colour token.
  for name in pairs(M.tokens) do
    if name:match('^mode_') then
      set('DoomBar_' .. name, { fg = p[name], bg = bg })
      -- Text on a block uses the editor background (or the bar's, if that's transparent).
      set('DoomPill_' .. name, { fg = p.base ~= 'NONE' and p.base or bg, bg = p[name], bold = true })
    end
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
    vim.api.nvim_set_hl(0, name, { fg = src.fg or p.text, bg = bg })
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
  table.insert(parts, M.file_icon(name, p.surface))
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
