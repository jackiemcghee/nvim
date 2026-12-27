-- Language servers, formatters and linters are installed by Mason into
-- ~/.local/share/nvim/mason (no sudo, no global npm). `:Mason` opens its UI.
--
-- To add a language:
--   1. Add its Mason package name to `tools` below (browse them in :Mason).
--   2. Restart. Language servers are switched on automatically.
--   3. Optional: put server settings in after/lsp/<server>.lua,
--      a formatter in plugins/format.lua, or a linter in plugins/lint.lua.

local tools = {
  -- Web
  'vtsls', -- TypeScript / JavaScript
  'eslint-lsp', -- ESLint diagnostics + fix on save
  'tailwindcss-language-server',
  'html-lsp',
  'css-lsp',
  'emmet-language-server',
  'graphql-language-service-cli',
  'prettier',

  -- Go. Needs Go on your PATH.
  'gopls',
  'golangci-lint',
  'golangci-lint-langserver',
  'templ', -- remove if you don't use templ

  -- Rust: rust-analyzer comes from rustup, see config/lsp.lua.
  'codelldb', -- debugger, see plugins/debug.lua

  -- Markdown
  'markdown-oxide', -- wiki-links, backlinks, heading completion

  -- Config files, shell, Docker
  'json-lsp',
  'yaml-language-server',
  'taplo', -- TOML
  'bash-language-server',
  'shellcheck', -- used by bash-language-server
  'shfmt',
  'dockerfile-language-server',
  'docker-compose-language-service',
  'hadolint', -- Dockerfile linter

  -- Neovim config itself
  'lua-language-server',
  'stylua',

  -- Builds tree-sitter parsers (plugins/treesitter.lua)
  'tree-sitter-cli',
}

require('mason').setup()

-- Switches on every installed server using nvim-lspconfig's ready-made configs
-- plus your overrides in after/lsp/.
require('mason-lspconfig').setup({
  automatic_enable = true,
})

-- Installs anything in `tools` that's missing, in the background on startup.
require('mason-tool-installer').setup({
  ensure_installed = tools,
  run_on_start = true,
})
