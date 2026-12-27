-- What Kirara remembers between roasts (used by config/roast.lua).
--
--   grudge book   the name of each problem she has called out, kept per project
--   scoreboard    points won by Kirara and Momo across all roast battles
--   hit counter   how many times you have opened the grudge book, because it is 1999
--
-- Kept in ~/.local/state/nvim/gyaru.json. Only problem names, file names, counts and dates
-- are stored, never code. A project's grudges are sent along with its next roast.
--
--   :Grudges    show this project's grudge book and the scoreboard
--   :Grudges!   burn this project's grudge book
local gyaru = require('config.gyaru')
local M = {}

local MAX_PER_PROJECT = 40
local path = vim.fn.stdpath('state') .. '/gyaru.json'

local function load()
  local data
  if vim.fn.filereadable(path) == 1 then
    local ok, decoded = pcall(function() return vim.json.decode(table.concat(vim.fn.readfile(path), '\n')) end)
    if ok and type(decoded) == 'table' then data = decoded end
  end
  data = data or {}
  data.projects = data.projects or {}
  data.score = data.score or { kirara = 0, momo = 0 }
  return data
end

local function save(data)
  vim.fn.mkdir(vim.fn.fnamemodify(path, ':h'), 'p')
  -- Write to a second file first, so a crash can't leave half a grudge book.
  local tmp = path .. '.tmp'
  if vim.fn.writefile({ vim.json.encode(data) }, tmp) == 0 then vim.uv.fs_rename(tmp, path) end
end

---The project a buffer belongs to: its Git root, or else its folder.
function M.project(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if name == '' then return vim.fn.getcwd() end
  return vim.fs.root(buf, '.git') or vim.fs.dirname(name)
end

local function find(list, title)
  for i, g in ipairs(list) do
    if g.title:lower() == title:lower() then return i, g end
  end
end

---Write problems into the book. The newest are last.
---@param titles string[]
function M.remember(project, file, titles)
  if #titles == 0 then return end
  local data = load()
  local list = data.projects[project] or {}
  for _, title in ipairs(titles) do
    local i, g = find(list, title)
    if i then table.remove(list, i) end
    g = g or { title = title, count = 0 }
    g.count, g.file, g.last = g.count + 1, file, os.date('%Y-%m-%d')
    list[#list + 1] = g
  end
  while #list > MAX_PER_PROJECT do table.remove(list, 1) end
  data.projects[project] = list
  save(data)
end

---Take back problems she lost to Momo.
---@param titles string[]
function M.forgive(project, titles)
  local data = load()
  local list = data.projects[project] or {}
  for _, title in ipairs(titles) do
    local i, g = find(list, title)
    if i then
      g.count = g.count - 1
      if g.count < 1 then table.remove(list, i) end
    end
  end
  data.projects[project] = #list > 0 and list or nil
  save(data)
end

---Add a battle to the scoreboard. Returns the new totals.
function M.score(kirara, momo)
  local data = load()
  local s = data.score
  s.kirara, s.momo = s.kirara + kirara, s.momo + momo
  s.last = kirara > momo and 'Kirara' or momo > kirara and 'Momo' or 'a draw'
  save(data)
  return s
end

---The book as a section for the prompt, or ''.
function M.book_text(project)
  local list = load().projects[project] or {}
  if #list == 0 then return '' end
  local out = { '\n\n=== GRUDGE BOOK ===\n' }
  for _, g in ipairs(list) do
    out[#out + 1] = ('- %s (%s, %d time%s, last %s)'):format(g.title, g.file, g.count, g.count == 1 and '' or 's', g.last)
  end
  return table.concat(out, '\n')
end

---The scoreboard as a section for the prompt, or '' before the first battle.
function M.score_text()
  local s = load().score
  if not s.last then return '' end
  return ('\n\n=== SCOREBOARD ===\n\nKirara %d, Momo %d. Last battle won by: %s.'):format(s.kirara, s.momo, s.last)
end

vim.api.nvim_create_user_command('Grudges', function(o)
  local project = M.project(0)
  local data = load()
  local list = data.projects[project] or {}
  local where = vim.fn.fnamemodify(project, ':~')
  if o.bang then
    if #list == 0 then return gyaru.notify('Nothing to burn. Suspicious 👀') end
    if vim.fn.confirm(('Burn all %d grudges for %s?'):format(#list, where), '&Yes\n&No', 2) ~= 1 then return end
    data.projects[project] = nil
    save(data)
    return gyaru.notify('Fine. Clean slate. I still remember, though 🔥')
  end

  data.visits = (data.visits or 0) + 1
  save(data)

  local lines = { '░▒▓█ THE GRUDGE BOOK █▓▒░  🔪', '~*~ ' .. where .. ' ~*~', '' }
  for i = #list, 1, -1 do
    local g = list[i]
    lines[#lines + 1] = ('- %s  (%s, x%d, %s)'):format(g.title, g.file, g.count, g.last)
  end
  if #list == 0 then lines[#lines + 1] = "Empty. You're either perfect or you haven't run :Roast ✨" end
  local s = data.score
  vim.list_extend(lines, {
    '',
    ('(¬_¬) Kirara %d : %d Momo ʕ•ᴥ•ʔ'):format(s.kirara, s.momo),
    '',
    ('you are visitor no. [%06d]'):format(data.visits),
    'best viewed in Neovim at 800x600',
  })
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.tbl_map(gyaru.kaomojify, lines))
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = 'wipe'
  vim.api.nvim_open_win(buf, true, { split = 'below', height = math.min(#lines, 15) })
  vim.keymap.set('n', 'q', '<cmd>bwipeout<cr>', { buffer = buf, silent = true, desc = 'Close grudge book' })
end, { bang = true, desc = "Show this project's grudge book (! to burn it)" })

return M
