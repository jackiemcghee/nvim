-- Everforest, dark background, medium contrast.
-- Other contrasts: 'hard' or 'soft'. See `:help everforest` for all options.
vim.g.everforest_background = 'medium'
vim.g.everforest_better_performance = 1
vim.g.everforest_enable_italic = 1
vim.g.everforest_diagnostic_virtual_text = 'colored'
-- No editor background: your terminal's own background shows through.
-- 2 would also clear the statusline, but that has its own colours (config/statusline.lua).
vim.g.everforest_transparent_background = 1

vim.o.background = 'dark'
vim.cmd.colorscheme('everforest')
