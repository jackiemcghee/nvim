-- Built-in LSP client: completion, keymaps and editor features for every server.
--
-- Servers are installed by Mason and switched on automatically (plugins/lsp.lua).
-- Per-server settings live in after/lsp/<server>.lua, which Neovim merges in by itself.

-- Defaults shared by every server.
vim.lsp.config('*', {
  root_markers = { '.git' },
})

-- Inlay hints (parameter names, types) everywhere; toggle with <leader>th.
vim.lsp.inlay_hint.enable(true)

-- rust-analyzer comes from rustup (`rustup component add rust-analyzer`), not Mason.
if vim.fn.executable('rust-analyzer') == 1 then
  vim.lsp.enable('rust_analyzer')
end

---Prefer a Telescope picker when available, otherwise the built-in function.
local function pick(picker, fallback)
  return function()
    local ok, builtin = pcall(require, 'telescope.builtin')
    if ok then builtin[picker]() else fallback() end
  end
end

local function on_attach(client, buf)
  local map = function(lhs, rhs, desc, mode)
    vim.keymap.set(mode or 'n', lhs, rhs, { buffer = buf, desc = desc })
  end

  -- Navigation. Neovim's own gr* keys, backed by Telescope pickers with a preview.
  -- (grn rename, gra code action and K hover are Neovim defaults and left as they are.)
  map('gd', pick('lsp_definitions', vim.lsp.buf.definition), 'Go to definition')
  map('gD', vim.lsp.buf.declaration, 'Go to declaration')
  map('grr', pick('lsp_references', vim.lsp.buf.references), 'References')
  map('gri', pick('lsp_implementations', vim.lsp.buf.implementation), 'Implementations')
  map('grt', pick('lsp_type_definitions', vim.lsp.buf.type_definition), 'Type definition')
  map('gO', pick('lsp_document_symbols', vim.lsp.buf.document_symbol), 'Document symbols')
  map('grl', vim.lsp.codelens.run, 'Run code lens')
  map('<leader>th', function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
  end, 'Toggle inlay hints')

  -- Built-in completion as you type. Vim's own keys drive the menu:
  -- <C-n>/<C-p> move, <C-y> accepts, <C-e> closes, <C-x><C-o> opens it on demand.
  if client:supports_method('textDocument/completion') then
    vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
  end

  -- Parameter info pops up automatically on "(" and ",".
  local triggers = vim.tbl_get(client.server_capabilities, 'signatureHelpProvider', 'triggerCharacters')
  if triggers and #triggers > 0 then
    vim.api.nvim_create_autocmd('InsertCharPre', {
      buffer = buf,
      group = vim.api.nvim_create_augroup('user_lsp_signature_' .. buf, { clear = true }),
      callback = function()
        if vim.tbl_contains(triggers, vim.v.char) then
          vim.schedule(function() vim.lsp.buf.signature_help({ focusable = false, silent = true }) end)
        end
      end,
    })
  end

  -- Highlight other uses of the symbol under the cursor.
  if client:supports_method('textDocument/documentHighlight') then
    local hl = vim.api.nvim_create_augroup('user_lsp_highlight_' .. buf, { clear = true })
    vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
      buffer = buf, group = hl, callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'BufLeave' }, {
      buffer = buf, group = hl, callback = vim.lsp.buf.clear_references,
    })
  end

  -- Run/test lenses above functions (gopls, rust-analyzer, ...).
  if client:supports_method('textDocument/codeLens') then
    if not pcall(vim.lsp.codelens.enable, true, { bufnr = buf }) then
      vim.lsp.codelens.refresh({ bufnr = buf }) -- pre-0.12 fallback
    end
  end
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('user_lsp_attach', { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client then on_attach(client, ev.buf) end
  end,
})
