-- General key bindings. Plugin and LSP bindings live next to their setup:
--   LSP: config/lsp.lua   Telescope: plugins/telescope.lua   Git: plugins/git.lua
--
-- Neovim already provides many IDE-style defaults (see `:help default-mappings`):
--   K hover · grn rename · gra code action · grr references · gri implementation
--   grt type definition · gO document symbols · [d ]d diagnostics · [b ]b buffers
--   [q ]q quickfix · <C-s> (insert) signature help · <C-x><C-o> (insert) completion
--   <C-n>/<C-p> next/previous item · <C-y> accept · <Tab>/<S-Tab> snippet fields
--   Q (0.13) add a cursor, see `:help multicursor`
local map = vim.keymap.set

map('n', '<Esc>', '<cmd>nohlsearch<cr>', { desc = 'Clear search highlight' })

-- Windows
map('n', '<C-h>', '<C-w>h', { desc = 'Window left' })
map('n', '<C-j>', '<C-w>j', { desc = 'Window below' })
map('n', '<C-k>', '<C-w>k', { desc = 'Window above' })
map('n', '<C-l>', '<C-w>l', { desc = 'Window right' })

-- Buffers
map('n', '<leader>bd', '<cmd>bdelete<cr>', { desc = 'Close buffer' })
map('n', '<leader>bo', '<cmd>%bdelete|edit#|bdelete#<cr>', { desc = 'Close other buffers' })

-- Editing
map('v', '<', '<gv', { desc = 'Outdent and keep selection' })
map('v', '>', '>gv', { desc = 'Indent and keep selection' })
map('v', 'J', ":m '>+1<cr>gv=gv", { desc = 'Move selection down', silent = true })
map('v', 'K', ":m '<-2<cr>gv=gv", { desc = 'Move selection up', silent = true })

-- Diagnostics
map('n', '<leader>cd', function() require('config.diagnostics').show() end, { desc = 'Line diagnostics' })
map('n', '<leader>xq', vim.diagnostic.setqflist, { desc = 'Diagnostics to quickfix' })

-- Toggles
map('n', '<leader>tw', '<cmd>set wrap!<cr>', { desc = 'Toggle wrap' })
map('n', '<leader>tv', function()
  local cfg = vim.diagnostic.config() or {}
  vim.diagnostic.config({ virtual_text = not cfg.virtual_text and { spacing = 4, prefix = '●' } or false })
end, { desc = 'Toggle inline diagnostics' })

-- Terminal (built-in :terminal in a bottom split)
map('n', '<leader>tt', function() require('config.terminal').toggle() end, { desc = 'Toggle terminal' })
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Terminal: normal mode' })

-- Plugin manager
vim.api.nvim_create_user_command('PackUpdate', function() vim.pack.update() end, { desc = 'Update plugins' })
