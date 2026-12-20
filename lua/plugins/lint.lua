-- Linters that aren't language servers (nvim-lint). Most linting already comes from
-- language servers: ESLint, golangci-lint, clippy (rust-analyzer) and shellcheck (bashls).
-- Add a filetype here to run a command-line linter on open and save;
-- `:help nvim-lint` lists the available linters. Install them via plugins/lsp.lua.
local lint = require('lint')

lint.linters_by_ft = {
  dockerfile = { 'hadolint' },
}

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost', 'InsertLeave' }, {
  group = vim.api.nvim_create_augroup('user_lint', { clear = true }),
  callback = function() lint.try_lint() end,
})
