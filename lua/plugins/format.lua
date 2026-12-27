-- Formatting on save (conform.nvim), then "code actions on save".
--
--   JS/TS/CSS/HTML/JSON/YAML/Markdown  Prettier (your project's own version and
--                                      .prettierrc win), then ESLint --fix
--   Go                                 gopls (gofumpt), then organise imports
--   Rust                               rust-analyzer (rustfmt)
--   Lua / shell                        stylua / shfmt
--
-- Anything not listed falls back to the language server's formatter.
-- <leader>cf formats now; <leader>tf toggles format-on-save (vim.g.autoformat).
local conform = require('conform')

-- Prettier settings used only when a project has no Prettier config of its own.
local PRETTIER_DEFAULTS = { '--single-quote', '--trailing-comma', 'none' }

local PRETTIER_CONFIGS = {
  '.prettierrc', '.prettierrc.json', '.prettierrc.json5', '.prettierrc.yaml', '.prettierrc.yml',
  '.prettierrc.toml', '.prettierrc.js', '.prettierrc.cjs', '.prettierrc.mjs', '.prettierrc.ts',
  'prettier.config.js', 'prettier.config.cjs', 'prettier.config.mjs', 'prettier.config.ts',
}

local function has_prettier_config(dir)
  if #vim.fs.find(PRETTIER_CONFIGS, { path = dir, upward = true, limit = 1 }) > 0 then
    return true
  end
  local pkg = vim.fs.find('package.json', { path = dir, upward = true, limit = 1 })[1]
  if pkg then
    local ok, json = pcall(vim.json.decode, table.concat(vim.fn.readfile(pkg), '\n'))
    return ok and type(json) == 'table' and json.prettier ~= nil
  end
  return false
end

local function prettier_args(_, ctx)
  return has_prettier_config(ctx.dirname) and {} or PRETTIER_DEFAULTS
end

local prettier = { 'prettier' }

conform.setup({
  formatters_by_ft = {
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    json = prettier,
    jsonc = prettier,
    css = prettier,
    scss = prettier,
    html = prettier,
    yaml = prettier,
    graphql = prettier,
    markdown = prettier,
    lua = { 'stylua' },
    sh = { 'shfmt' },
    bash = { 'shfmt' },
  },
  default_format_opts = { lsp_format = 'fallback' },
  formatters = {
    prettier = { prepend_args = prettier_args },
    shfmt = { prepend_args = { '-i', '2' } },
  },
})

-- Code actions run after formatting, per filetype.
local actions_on_save = {
  go = { 'source.organizeImports' },
  javascript = { 'source.fixAll.eslint' },
  javascriptreact = { 'source.fixAll.eslint' },
  typescript = { 'source.fixAll.eslint' },
  typescriptreact = { 'source.fixAll.eslint' },
}

---Run one code action kind synchronously on the whole buffer.
local function code_action_sync(buf, kind)
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(buf),
    range = {
      start = { line = 0, character = 0 },
      ['end'] = { line = vim.api.nvim_buf_line_count(buf), character = 0 },
    },
    context = { only = { kind }, diagnostics = {} },
  }
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf, method = 'textDocument/codeAction' })) do
    local resp = client:request_sync('textDocument/codeAction', params, 2000, buf)
    for _, action in ipairs(resp and resp.result or {}) do
      if not action.edit and client:supports_method('codeAction/resolve') then
        local resolved = client:request_sync('codeAction/resolve', action, 2000, buf)
        action = resolved and resolved.result or action
      end
      if action.edit then
        vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
      end
      local cmd = type(action.command) == 'table' and action.command
        or (type(action.command) == 'string' and action)
      if cmd then
        client:request_sync('workspace/executeCommand', { command = cmd.command, arguments = cmd.arguments }, 2000, buf)
      end
    end
  end
end

local function trim_trailing_whitespace(buf)
  if vim.b[buf].keep_trailing_whitespace then return end
  local view = vim.fn.winsaveview()
  vim.cmd([[keeppatterns silent! %s/\s\+$//e]])
  vim.fn.winrestview(view)
end

vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('user_format_on_save', { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= '' then return end
    trim_trailing_whitespace(ev.buf)
    if vim.g.autoformat == false or vim.b[ev.buf].autoformat == false then return end
    conform.format({ bufnr = ev.buf, timeout_ms = 3000 })
    for _, kind in ipairs(actions_on_save[vim.bo[ev.buf].filetype] or {}) do
      code_action_sync(ev.buf, kind)
    end
  end,
})

vim.keymap.set({ 'n', 'x' }, '<leader>cf', function() conform.format({ async = true }) end, { desc = 'Format' })
vim.keymap.set('n', '<leader>tf', function()
  vim.g.autoformat = vim.g.autoformat == false
  vim.notify('Format on save: ' .. (vim.g.autoformat and 'on' or 'off'))
end, { desc = 'Toggle format on save' })
