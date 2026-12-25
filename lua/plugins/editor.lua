-- Small editing helpers.

-- Icons (Material-style file icons). Pretends to be nvim-web-devicons so Telescope,
-- Oil and Diffview pick them up.
require('mini.icons').setup({ style = vim.g.have_nerd_font and 'glyph' or 'ascii' })
MiniIcons.mock_nvim_web_devicons()

require('mini.pairs').setup() -- auto-close brackets and quotes
require('mini.surround').setup() -- sa/sd/sr: add, delete, replace surroundings
require('mini.ai').setup() -- better a/i text objects (arguments, function calls, ...)

-- Auto close and rename HTML/JSX tags.
require('nvim-ts-autotag').setup({
  opts = { enable_close = true, enable_rename = true, enable_close_on_slash = false },
})

-- File explorer: edit directories like text (rename = edit the line, delete = dd, :w applies).
-- `-` opens the parent directory of the current file.
require('oil').setup({
  default_file_explorer = true,
  view_options = { show_hidden = true },
  keymaps = { ['q'] = 'actions.close' },
})
vim.keymap.set('n', '-', '<cmd>Oil<cr>', { desc = 'Open parent directory' })
vim.keymap.set('n', '<leader>e', function() require('oil').toggle_float() end, { desc = 'File explorer (float)' })

-- Pop-up help for key sequences (press <leader> and wait).
local wk = require('which-key')
wk.setup({ preset = 'modern', icons = { mappings = vim.g.have_nerd_font } })
wk.add({
  { '<leader>a', group = 'claude' },
  { '<leader>b', group = 'buffer' },
  { '<leader>c', group = 'code' },
  { '<leader>d', group = 'debug' },
  { '<leader>f', group = 'find' },
  { '<leader>g', group = 'git' },
  { '<leader>h', group = 'git hunk' },
  { '<leader>m', group = 'markdown' },
  { '<leader>t', group = 'toggle' },
  { '<leader>x', group = 'lists' },
})
