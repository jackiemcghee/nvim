-- BreezeNV: KDE Breeze Dark backgrounds with Nordic's text and syntax colours.
-- The editor itself has no background, so the terminal's shows through.
--
-- Built on nordic.nvim: only Nordic's background shades are replaced (before it
-- derives cursorline, selection, diff and float colours from them), so every
-- foreground colour is Nordic's own. Any options you pass to require('nordic').setup()
-- still apply, except transparency, which BreezeNV sets itself (see `transparent` below).

-- Breeze Dark colours (KDE BreezeDark colour scheme).
local breeze = {
  view = '#1B1E20', -- View background: not painted, but diff colours are mixed from it
  view_alt = '#232629', -- View alternate background: inline code, Telescope prompt
  window = '#2A2E32', -- Window background: statusline, tabline, floating windows
  button = '#31363B', -- Button background: diagnostic virtual text, Telescope preview line
}

local config = require('nordic.config')
local blend = require('nordic.utils').blend
-- Keep Nordic's own settings untouched, so `:colorscheme nordic` still looks like Nordic.
local saved = vim.deepcopy(config.options)

require('nordic').load({
  transparent = { bg = true, float = false }, -- no editor background; floats stay solid
  on_palette = function(p)
    saved.on_palette(p) -- keep any on_palette override you set for Nordic
    p.gray0 = breeze.view
    p.black2 = breeze.view_alt
    p.black0 = breeze.window -- statusline, tabline, borders
    p.black1 = breeze.window -- floating windows and popups
    p.gray1 = breeze.button
  end,
  after_palette = function(p)
    -- Nordic mixes these from the editor background, so with none they would vanish.
    p.diff.change0 = blend(p.blue1, breeze.view, 0.05)
    p.diff.change1 = blend(p.blue2, breeze.view, 0.2)
    p.diff.add = blend(p.green.base, breeze.view, 0.2)
    p.diff.delete = blend(p.red.base, breeze.view, 0.2)
    saved.after_palette(p) -- keep any after_palette override you set for Nordic
  end,
  on_highlight = function(hl, p)
    hl.Substitute.fg = breeze.window -- dark text on red, as without transparency
    saved.on_highlight(hl, p) -- keep any on_highlight override you set for Nordic
  end,
})

config.options = saved
vim.g.colors_name = 'breezenv'
