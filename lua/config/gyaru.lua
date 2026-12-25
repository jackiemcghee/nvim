-- Gyaru mode: Neovim, but she has opinions.
--
--   on save      complains (with a knife) if the file still has errors, and flails when
--                you fix them
--   on yank      hot pink flash (used by config/autocmds.lua)
--   statusline   sparkle when the file is clean, skull when it has errors
--   when idle    she turns up in the statusline and watches, and panics when you catch her
--   :Roast       code reviews with opinions; see config/roast.lua
--
-- Emoji show up as empty boxes in most coding fonts, so everything here is drawn with
-- Nerd Font glyphs (see `glyphs`), and any emoji Claude sends are swapped for them.
-- With vim.g.have_nerd_font = false they become plain ASCII.
--
-- Set vim.g.gyaru = false in init.lua to turn off everything except :Roast.
local M = {}

local group = vim.api.nvim_create_augroup('user_gyaru', { clear = true })
local ERROR = vim.diagnostic.severity.ERROR
M.nickname = 'Hachi-pi' -- from "hachi", eight: the first roast scored 8/10

-- Emoji -> { Nerd Font glyph, ASCII stand-in }. Add a row to teach her a new one.
local nerd = vim.g.have_nerd_font
local glyphs = {
  ['✨'] = { '\u{f0674}', '*' }, -- creation (sparkles)
  ['💀'] = { '\u{f068c}', 'x_x' }, -- skull
  ['💅'] = { '\u{f13b5}', '~' }, -- lipstick
  ['💖'] = { '\u{f02d1}', '<3' }, -- heart
  ['💔'] = { '\u{f02d4}', '</3' }, -- heart_broken
  ['🔥'] = { '\u{f0238}', '^^' }, -- fire
  ['👑'] = { '\u{f01a5}', 'WWW' }, -- crown
  ['🔪'] = { '\u{f09fb}', '-|==>' }, -- knife
  ['🎀'] = { '\u{f0460}', '>o<' }, -- ribbon
  ['🌸'] = { '\u{f024a}', '@' }, -- flower
  ['💎'] = { '\u{f01c8}', '<>' }, -- diamond_stone
  ['👀'] = { '\u{f0208}', 'o_o' }, -- eye
  ['😭'] = { '\u{f0c6c}', 'T_T' }, -- emoticon_cry
  ['😈'] = { '\u{f0c6f}', '>:)' }, -- emoticon_devil
  ['😎'] = { '\u{f0c6b}', 'B)' }, -- emoticon_cool
  ['👏'] = { '\u{f194b}', '*clap*' }, -- hand_clap
  ['👎'] = { '\u{f0511}', '(-)' }, -- thumb_down
  ['⭐'] = { '\u{f04ce}', '*' }, -- star
  ['🎉'] = { '\u{f1056}', '\\o/' }, -- party_popper
  ['🍑'] = { '\u{f1042}', '(`)' }, -- fruit_cherries (there's no peach)
  ['😊'] = { '\u{f0c71}', '^_^' }, -- emoticon_happy
  ['🤝'] = { '\u{f10f1}', '<3' }, -- hand_heart
  ['⚰'] = { '\u{f0b7f}', 'RIP' }, -- coffin
  ['⚠'] = { '\u{f0026}', '(!)' }, -- alert
}
-- Near misses, so they still get a glyph.
for alias, emoji in pairs({
  ['💕'] = '💖', ['💗'] = '💖', ['💘'] = '💖', ['💓'] = '💖', ['❤'] = '💖', ['♡'] = '💖',
  ['☠'] = '💀', ['💄'] = '💅', ['🌟'] = '⭐', ['★'] = '⭐', ['☆'] = '⭐', ['💫'] = '✨',
  ['😢'] = '😭', ['🥺'] = '😭', ['🙄'] = '👀', ['🚨'] = '⚠', ['🌺'] = '🌸', ['🪦'] = '⚰', ['🥰'] = '😊', ['☺'] = '😊', ['🫶'] = '🤝',
}) do
  glyphs[alias] = glyphs[emoji]
end

local function glyph(emoji) return glyphs[emoji][nerd and 1 or 2] end

-- Characters to drop if they have no glyph: emoji, pictographs and their joiners.
local function is_emoji(code)
  return (code >= 0x1F000 and code <= 0x1FAFF) -- emoji
    or (code >= 0x2600 and code <= 0x27BF and code ~= 0x2665 and code ~= 0x2713 and code ~= 0x2717)
    or (code >= 0x2B00 and code <= 0x2BFF)
    or code == 0xFE0F or code == 0x200D or code == 0x20E3
end

---Swap emoji for glyphs. Glyphs are wider than one cell, so they always get room after them.
function M.glyphify(text)
  local out, pending = {}, false
  for char in text:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
    if glyphs[char] then
      out[#out + 1] = (pending and ' ' or '') .. glyph(char)
      pending = true
    elseif char == '～' then
      out[#out + 1] = '~'
      pending = false
    elseif not (#char > 1 and is_emoji(vim.fn.char2nr(char))) then
      if pending and not char:match('%s') then out[#out + 1] = ' ' end
      out[#out + 1] = char
      pending = false
    end
  end
  return table.concat(out)
end

function M.notify(msg, level) vim.notify(M.glyphify(msg), level) end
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
  if error_count(buf) > 0 then return '%#DoomError#' .. glyph('💀') .. ' ' end
  return '%#GyaruMood#' .. glyph('✨') .. ' '
end

-- Little statusline performances. One of each kind is picked at random; add your own.
-- 🔪 and friends become glyphs.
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
    { '( 0_0)', '\\(^o^)/', '/(^o^)\\', '\\(^o^)/', '/(^o^)\\', '\\(^o^)/ 💖' },
    { '( o_o)', '( *o*)', '( *o*) ✨', '( >///<) ✨', '( -_-) whatever' },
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
    frame = frames[i] and M.glyphify(frames[i])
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
