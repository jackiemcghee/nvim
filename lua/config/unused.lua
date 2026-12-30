-- Unused code keeps its own colours, turned down.
--
-- Language servers tag unused variables, functions and imports as "unnecessary", and
-- Neovim paints them all in the comment colour. This dims each name's normal colour
-- instead, so an unused function still looks like a function.

-- 1 is full colour, 0 is invisible.
local AMOUNT = 0.7
-- What to fade towards when the colour scheme has a transparent background (Breeze Dark).
local FALLBACK_BG = 0x1B1E20
-- Above tree-sitter (100), language server colours (125) and diagnostics (150 and up).
local PRIORITY = 190

local made = {} -- highlight groups created so far, by colour

---The name of a highlight group for `group`'s text colour, dimmed.
local function dimmed(group)
  local normal = vim.api.nvim_get_hl(0, { name = 'Normal', link = false })
  local fg = vim.api.nvim_get_hl(0, { name = group, link = false }).fg or normal.fg
  if not fg then return end
  local bg, colour = normal.bg or FALLBACK_BG, 0
  for _, unit in ipairs({ 0x10000, 0x100, 1 }) do
    local f, b = math.floor(fg / unit) % 256, math.floor(bg / unit) % 256
    colour = colour + math.floor(AMOUNT * f + (1 - AMOUNT) * b + 0.5) * unit
  end
  if not made[colour] then
    made[colour] = ('Unused%06X'):format(colour)
    vim.api.nvim_set_hl(0, made[colour], { fg = colour })
  end
  return made[colour]
end

---Dim one diagnostic's range, using the tree-sitter colours underneath it.
local function dim(buf, ns, d)
  local top, bottom = d.lnum, d.end_lnum or d.lnum
  local lines = vim.api.nvim_buf_get_lines(buf, top, bottom + 1, false)
  local group = {} -- group[row][col]: the highlight group each byte ends up with

  ---Give a range a colour. Later calls win, as they do in tree-sitter's own highlighting.
  local function paint(name, r1, c1, r2, c2)
    for row = math.max(r1, top), math.min(r2, bottom) do
      local line = lines[row - top + 1]
      if line then
        local from = math.max(row == r1 and c1 or 0, row == top and d.col or 0)
        local to = math.min(row == r2 and c2 or #line, row == bottom and d.end_col or #line, #line)
        group[row] = group[row] or {}
        for col = from, to - 1 do group[row][col] = name end
      end
    end
  end

  paint('Normal', top, 0, bottom, math.huge)
  local ok, parser = pcall(vim.treesitter.get_parser, buf, nil, { error = false })
  if ok and parser then
    parser:parse({ top, bottom + 1 })
    parser:for_each_tree(function(tree, ltree)
      local lang = ltree:lang()
      local query = vim.treesitter.query.get(lang, 'highlights')
      if not query then return end
      for id, node in query:iter_captures(tree:root(), buf, top, bottom + 1) do
        local name = query.captures[id]
        if not (vim.startswith(name, '_') or name == 'spell' or name == 'nospell' or name == 'conceal') then
          paint('@' .. name .. '.' .. lang, node:range())
        end
      end
    end)
  end

  -- Draw each run of one colour.
  for row, cols in pairs(group) do
    local col, stop = row == top and d.col or 0, #lines[row - top + 1]
    while col < stop do
      local name, start = cols[col], col
      repeat col = col + 1 until col >= stop or cols[col] ~= name
      local hl = name and dimmed(name)
      if hl then
        vim.api.nvim_buf_set_extmark(buf, ns, row, start, { end_col = col, hl_group = hl, priority = PRIORITY })
      end
    end
  end
end

local function namespace(id) return vim.api.nvim_create_namespace('user_unused_' .. id) end

vim.diagnostic.handlers['user/unused'] = {
  show = function(id, buf, diagnostics)
    buf = buf == 0 and vim.api.nvim_get_current_buf() or buf
    if not vim.api.nvim_buf_is_loaded(buf) then return end
    local ns, lines = namespace(id), vim.api.nvim_buf_line_count(buf)
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    for _, d in ipairs(diagnostics) do
      if d._tags and d._tags.unnecessary and d.lnum < lines then dim(buf, ns, d) end
    end
  end,
  hide = function(id, buf)
    if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_buf_clear_namespace(buf, namespace(id), 0, -1) end
  end,
}

-- Switch off Neovim's flat grey, now and after every colour scheme change.
local function reset()
  made = {}
  vim.api.nvim_set_hl(0, 'DiagnosticUnnecessary', {})
end
reset()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('user_unused', { clear = true }),
  callback = function()
    reset()
    vim.schedule(vim.diagnostic.show) -- repaint in the new colours
  end,
})
