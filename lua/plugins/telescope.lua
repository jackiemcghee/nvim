-- Telescope: fuzzy finder for files, text, symbols, git and more.
-- Needs ripgrep and fd (Debian: `sudo apt install ripgrep fd-find`).
local telescope = require('telescope')
local builtin = require('telescope.builtin')
local actions = require('telescope.actions')

telescope.setup({
  defaults = {
    sorting_strategy = 'ascending',
    layout_config = { prompt_position = 'top', width = 0.9, height = 0.85 },
    path_display = { 'filename_first' },
    -- Never show these. .gitignore is respected too.
    file_ignore_patterns = {
      '^%.git/', '/%.git/', 'node_modules/', '%.idea/', '^target/', '/target/',
      '^dist/', '/dist/', '%.next/', '^coverage/', '/coverage/',
    },
    mappings = {
      i = {
        ['<Esc>'] = actions.close, -- close at once instead of going to normal mode
      },
    },
  },
  pickers = {
    find_files = { hidden = true },
    live_grep = { additional_args = { '--hidden' } },
    buffers = { sort_mru = true, ignore_current_buffer = true },
  },
  extensions = {
    ['ui-select'] = { require('telescope.themes').get_dropdown() },
  },
})

-- fzf-native gives faster, smarter matching; ui-select makes vim.ui.select (code actions,
-- and in 0.13 also z=, :browse, :tselect) use Telescope.
pcall(telescope.load_extension, 'fzf')
pcall(telescope.load_extension, 'ui-select')

local map = function(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { desc = desc }) end

-- All finder keys sit under <leader>f ("find").
map('<leader><space>', builtin.buffers, 'Open buffers')
map('<leader>ff', builtin.find_files, 'Files')
map('<leader>fg', builtin.live_grep, 'Grep in project')
map('<leader>fw', builtin.grep_string, 'Grep word under cursor')
map('<leader>fo', builtin.oldfiles, 'Recent files')
map('<leader>fc', builtin.commands, 'Commands')
map('<leader>fh', builtin.help_tags, 'Help')
map('<leader>fk', builtin.keymaps, 'Key bindings')
map('<leader>fr', builtin.resume, 'Resume last search')
map('<leader>fd', builtin.diagnostics, 'Diagnostics')
map('<leader>fs', builtin.lsp_document_symbols, 'Symbols in file')
map('<leader>fS', builtin.lsp_dynamic_workspace_symbols, 'Symbols in project')
map('<leader>f/', builtin.current_buffer_fuzzy_find, 'Search in buffer')
map('<leader>gb', builtin.git_branches, 'Branches')
map('<leader>gs', builtin.git_status, 'Changed files')
