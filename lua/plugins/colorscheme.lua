-- Everforest, dark background, medium contrast.
-- Other contrasts: 'hard' or 'soft'. See `:help everforest` for all options.
vim.g.everforest_background = "medium"
vim.g.everforest_better_performance = 1
vim.g.everforest_enable_italic = 1
vim.g.everforest_diagnostic_virtual_text = "colored"
vim.g.everforest_transparent_background = 1 -- no editor background; the terminal's shows through

-- Nordic: same transparent background, so switching schemes keeps it.
require("nordic").setup({
  transparent = { bg = true },
})

vim.o.background = "dark"
vim.cmd.colorscheme("motoko") -- colors/motoko.lua: Breeze Dark backgrounds, Nordic-derived text
