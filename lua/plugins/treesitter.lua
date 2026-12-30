-- Tree-sitter: syntax highlighting, folding and code structure.
--
-- Highlighting is built into Neovim; it only needs parsers. Neovim ships parsers for
-- C, Lua, Vimscript, Vim help, Markdown and queries. tree-sitter-manager.nvim builds the
-- rest. It needs the `tree-sitter` CLI (Mason installs it, see plugins/lsp.lua) and a
-- C compiler. See the plugin's README for its commands to list, add or update parsers.
local parsers = {
  'bash', 'css', 'csv', 'diff', 'dockerfile', 'git_config', 'git_rebase', 'gitattributes',
  'gitcommit', 'gitignore', 'go', 'gomod', 'gosum', 'gowork', 'graphql', 'html',
  'ini', 'javascript', 'jsdoc', 'json', 'make', 'mermaid', 'proto',
  'regex', 'rust', 'scss', 'sql', 'templ', 'toml', 'tsx', 'typescript', 'xml', 'yaml',
}

local ok, manager = pcall(require, 'tree-sitter-manager')
if ok then
  manager.setup({
    ensure_installed = parsers,
    auto_install = true, -- install a missing parser the first time you open that file type
  })
end

-- Start highlighting for any buffer whose language has a parser.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user_treesitter', { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if lang and vim.treesitter.language.add(lang) then
      pcall(vim.treesitter.start, ev.buf, lang)
    end
  end,
})

-- Sticky scroll (the enclosing function/class pinned to the top of the window) is off.
-- The plugin stays for the jump below; `:TSContext toggle` shows the header for now.
require('treesitter-context').setup({ enable = false, max_lines = 3, multiline_threshold = 1 })
vim.keymap.set('n', '<leader>cu', function() require('treesitter-context').go_to_context(vim.v.count1) end,
  { desc = 'Jump to enclosing context' })
