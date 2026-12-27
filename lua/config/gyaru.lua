-- Gyaru mode: Neovim, but she has opinions.
--
--   on save      complains (with a knife) if the file still has errors, and flails when
--                you fix them
--   on yank      hot pink flash (used by config/autocmds.lua)
--   statusline   ^_^ when the file is clean, x_x when it has errors
--   when idle    she turns up in the statusline and watches, and panics when you catch her
--   :Roast       code reviews with opinions; see config/roast.lua
--
-- Emoji show up as empty boxes in most coding fonts, so everyone here speaks in emoticons
-- and kaomoji (see `faces`), and any emoji Claude sends are swapped for them. The one
-- exception is the knife in the statusline, which is a Nerd Font glyph and is sacred.
--
-- Set vim.g.gyaru = false in init.lua to turn off everything except :Roast.
local M = {}

local group = vim.api.nvim_create_augroup('user_gyaru', { clear = true })
local ERROR = vim.diagnostic.severity.ERROR
M.nickname = 'Hachi-pi' -- from "hachi", eight: the first roast scored 8/10

-- The statusline knife. Do not touch the knife.
M.knife = vim.g.have_nerd_font and '\u{f09fb}' or '-|==>'

-- Emoji -> emoticon. Add a row to teach her a new one. Iosevka Term has all
-- of these characters, one cell wide, so nothing wobbles.
local faces = {
  ['✨'] = '⋆✧⋆',
  ['💀'] = '(x_x)',
  ['💅'] = '(¬‿¬)',
  ['💖'] = '♡',
  ['💔'] = '</3',
  ['🔥'] = '(╯°□°)╯',
  ['👑'] = 'vVv',
  ['🔪'] = '-|==>',
  ['🎀'] = '>8<',
  ['🌸'] = '✿',
  ['💎'] = '<>',
  ['👀'] = '(o_o)',
  ['😭'] = '(╥_╥)',
  ['😈'] = '>:)',
  ['😎'] = 'B-)',
  ['👏'] = 'clap clap',
  ['👎'] = '(¬_¬)',
  ['⭐'] = '★',
  ['🎉'] = '☆\\(^o^)/☆',
  ['🍑'] = '(ω)', -- it's a peach
  ['😊'] = '(◕‿◕)',
  ['🤝'] = '⊂(^_^)⊃',
  ['⚰'] = 'R.I.P.',
  ['⚠'] = '(!!)',
}
-- Near misses, so they still get a face.
for alias, emoji in pairs({
  ['💕'] = '💖', ['💗'] = '💖', ['💘'] = '💖', ['💓'] = '💖', ['❤'] = '💖',
  ['☠'] = '💀', ['💄'] = '💅', ['🌟'] = '⭐', ['💫'] = '✨',
  ['😢'] = '😭', ['🥺'] = '😭', ['🙄'] = '👎', ['🚨'] = '⚠', ['🌺'] = '🌸', ['🪦'] = '⚰', ['🥰'] = '😊', ['🫶'] = '🤝',
}) do
  faces[alias] = faces[emoji]
end

-- Symbols from the emoji ranges that Iosevka Term has, so they can stay as they are.
local keep = {}
for _, char in ipairs(vim.fn.split('♥♡★☆♪♫♬♩♠♣♦☀☼☺☻☹♀♂✧✦✿❀❁❄✓✗✖', '\\zs')) do
  keep[vim.fn.char2nr(char)] = true
end

-- Characters to drop if they have no emoticon: emoji, pictographs and their joiners.
local function is_emoji(code)
  if keep[code] then return false end
  return (code >= 0x1F000 and code <= 0x1FAFF) -- emoji
    or (code >= 0x2600 and code <= 0x27BF)
    or (code >= 0x2B00 and code <= 0x2BFF)
    or code == 0xFE0F or code == 0x200D or code == 0x20E3
end

---Swap emoji for emoticons, with a space either side so they don't run into the words.
function M.kaomojify(text)
  local out, last = {}, ' '
  local after_face = false
  for char in text:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
    local face = faces[char]
    if face then
      out[#out + 1] = (last:match('%s') and '' or ' ') .. face
      last, after_face = face, true
    elseif char == '～' then
      out[#out + 1] = '~'
      last, after_face = '~', false
    elseif not (#char > 1 and is_emoji(vim.fn.char2nr(char))) then
      if after_face and char:match('[%w(]') then out[#out + 1] = ' ' end
      out[#out + 1] = char
      last, after_face = char, false
    end
  end
  return table.concat(out)
end

function M.notify(msg, level) vim.notify(M.kaomojify(msg), level) end
local notify = M.notify

function M.enabled() return vim.g.gyaru ~= false end

local function error_count(buf) return vim.diagnostic.count(buf, { severity = ERROR })[ERROR] or 0 end

-- Colours. Colour schemes clear highlights, so set it again whenever one loads.
local function set_highlights()
  vim.api.nvim_set_hl(0, 'GyaruYank', { fg = '#1b1e20', bg = '#ff69b4', bold = true })
  vim.api.nvim_set_hl(0, 'GyaruGlyph', { fg = '#ff69b4' })
  vim.api.nvim_set_hl(0, 'MomoGlyph', { fg = '#ffb07c' })
  local bar = vim.api.nvim_get_hl(0, { name = 'StatusLine', link = false })
  vim.api.nvim_set_hl(0, 'GyaruMood', { fg = '#ff69b4', bg = bar.bg })
end
set_highlights()
vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_highlights })

---Highlight group for yanked text.
function M.yank_group() return M.enabled() and 'GyaruYank' or 'IncSearch' end

---Statusline mood for a buffer, or '' when there is no language server to judge it.
function M.mood(buf)
  if not M.enabled() or #vim.lsp.get_clients({ bufnr = buf }) == 0 then return '' end
  if error_count(buf) > 0 then return '%#DoomError#x_x' end
  return '%#GyaruMood#^_^'
end

-- Little statusline performances. One of each kind is picked at random; add your own.
-- 🔪 becomes M.knife.
local acts = {
  caught = {
    { '( 0_0)', '( 0_0)', '( >///<)', '( >///<)', '\\(>///<)/', '/(>///<)\\', '( >///<)' },
    { '( 0_0)', '\\(>o<)/', '/(>o<)\\', '\\(>o<)/', '/(>o<)\\', '( -_-)', '( -_-) i was stretching' },
    { '( 0_0)', '( o_o) 🔪', '( >_>) 🔪', '( <_<) 🔪', '( ^_^;)', '( ^_^;) what knife' },
    { '( 0_0)', '( 0_0)', '( e_e)', '( >///<)', "( >///<) don't say aww" },
  },
  stab = {
    { '( e_e)', '( e_e) 🔪', '(>_<)/ 🔪', '(>_<)_ 🔪', '(>_<)/ 🔪', '(>_<)_ 🔪', '( -_-) 🔪' },
    { '( ^_^)', '( ^_^) 🔪', '( ^_^)/ 🔪 🔪', '( ^_^)/ 🔪 🔪 🔪', '( ^_^) fix it' },
  },
  flail = {
    { '( 0_0)', '\\(^o^)/', '/(^o^)\\', '\\(^o^)/', '/(^o^)\\', '\\(^o^)/ ♡' },
    { '( o_o)', '( *o*)', '( *o*) ⋆✧⋆', '( >///<) ⋆✧⋆', '( -_-) whatever' },
  },
}
local FRAME = 280 -- ms per frame; the last frame is held for longer
local frame ---@type string?
local playing = false

---Play a random act of this kind in the statusline, unless one is already on.
function M.perform(kind)
  if playing or not M.enabled() then return end
  playing = true
  local frames = acts[kind][math.random(#acts[kind])]
  local function step(i)
    frame = frames[i] and (frames[i]:gsub('🔪', M.knife))
    playing = frame ~= nil
    vim.cmd.redrawstatus()
    if playing then vim.defer_fn(function() step(i + 1) end, i == #frames and FRAME * 4 or FRAME) end
  end
  step(1)
end

-- Lurking: leave Neovim alone for a while and she appears in the statusline, watching.
local LURK_AFTER = 3 * 60 * 1000 -- ms without a key press
local last_key, stare = vim.uv.now(), 0
vim.on_key(function()
  last_key = vim.uv.now()
  if stare > 0 then
    stare = 0
    vim.schedule(function() M.perform('caught') end)
  end
end, vim.api.nvim_create_namespace('user_gyaru_lurk'))

---Check whether it's time to lurk. Runs every 20 seconds, and she glances around each time.
function M.check_idle()
  if not M.enabled() or vim.uv.now() - last_key < LURK_AFTER then return end
  stare = stare + 1
  vim.cmd.redrawstatus()
end
assert(vim.uv.new_timer()):start(20000, 20000, vim.schedule_wrap(M.check_idle))

---Statusline face while performing or lurking, or ''.
function M.lurk()
  if not M.enabled() then return '' end
  if frame then return '%#GyaruMood#' .. frame .. ' ' end
  if stare == 0 then return '' end
  return '%#GyaruMood#' .. (stare % 2 == 1 and '( >_>)' or '( <_<)')
end

-- Comments on save. Clean files only get a comment if they had errors last time.
vim.api.nvim_create_autocmd('BufWritePost', {
  group = group,
  callback = function(ev)
    if not M.enabled() then return end
    local n = error_count(ev.buf)
    if n > 0 then
      notify(('Ehh?! %d error%s and you SAVED it? Yabai 💀'):format(n, n == 1 and '' or 's'), vim.log.levels.WARN)
      M.perform('stab')
    elseif (vim.b[ev.buf].gyaru_errors or 0) > 0 then
      notify(('No errors? Who ARE you, %s~ ✨'):format(M.nickname))
      M.perform('flail')
    end
    vim.b[ev.buf].gyaru_errors = n
  end,
})

return M
