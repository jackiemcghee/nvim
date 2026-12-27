-- Rendered Markdown inside the editor (headings, tables, checkboxes, code blocks).
-- Off by default so .md files open as plain text; <leader>mp toggles it.
require('render-markdown').setup({
  enabled = false,
  file_types = { 'markdown' },
})

vim.keymap.set('n', '<leader>mp', '<cmd>RenderMarkdown toggle<cr>', { desc = 'Toggle rendered Markdown' })
