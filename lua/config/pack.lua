-- Plugins, installed with the built-in plugin manager (vim.pack, `:help vim.pack`).
--
-- On first start everything is cloned into ~/.local/share/nvim/site/pack/core/opt.
-- Exact versions are recorded in nvim-pack-lock.json next to this config: commit it
-- to get the same versions on another machine.
--
--   :PackUpdate                    update all plugins (review, then :write to apply)
--   :lua vim.pack.del({ 'name' })  remove a plugin after deleting it from the list below

local gh = function(repo) return 'https://github.com/' .. repo end

-- Build steps after install/update. Must be defined before vim.pack.add().
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('user_pack_build', { clear = true }),
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'telescope-fzf-native.nvim' and (kind == 'install' or kind == 'update') then
      vim.system({ 'make' }, { cwd = ev.data.path }, function(res)
        if res.code ~= 0 then
          vim.schedule(function()
            vim.notify('telescope-fzf-native build failed (needs make + gcc):\n' .. (res.stderr or ''),
              vim.log.levels.WARN)
          end)
        end
      end)
    end
  end,
})

vim.pack.add({
  -- Shared libraries
  gh('nvim-lua/plenary.nvim'),
  gh('nvim-mini/mini.nvim'), -- icons, pairs, surround, text objects

  -- Look. BreezeNV (colors/breezenv.lua) is the one loaded and needs nordic.nvim;
  -- the others are installed so you can switch with :colorscheme everforest, nord or nordic.
  gh('sainnhe/everforest'),
  gh('shaunsingh/nord.nvim'),
  gh('AlexvZyl/nordic.nvim'),

  -- Finding things
  gh('nvim-telescope/telescope.nvim'),
  gh('nvim-telescope/telescope-fzf-native.nvim'),
  gh('nvim-telescope/telescope-ui-select.nvim'),
  gh('stevearc/oil.nvim'), -- edit the file system like a buffer
  gh('folke/which-key.nvim'), -- shows pending key bindings

  -- Syntax (highlighting itself is built in)
  gh('romus204/tree-sitter-manager.nvim'), -- installs parsers (nvim-treesitter is archived)
  gh('nvim-treesitter/nvim-treesitter-context'), -- sticky scroll
  gh('windwp/nvim-ts-autotag'), -- auto close/rename HTML & JSX tags

  -- Git
  gh('lewis6991/gitsigns.nvim'),
  gh('NeogitOrg/neogit'),
  gh('dlyongemallo/diffview.nvim'), -- maintained fork of sindrets/diffview.nvim

  -- Language servers, formatters, linters
  gh('neovim/nvim-lspconfig'), -- ready-made server configs (lsp/*.lua)
  gh('mason-org/mason.nvim'),
  gh('mason-org/mason-lspconfig.nvim'),
  gh('WhoIsSethDaniel/mason-tool-installer.nvim'),
  gh('stevearc/conform.nvim'),
  gh('mfussenegger/nvim-lint'),

  -- Debugging
  gh('mfussenegger/nvim-dap'),

  -- Markdown
  gh('MeanderingProgrammer/render-markdown.nvim'),

  -- AI
  gh('coder/claudecode.nvim'), -- Claude Code CLI with editor context and native diffs
}, { confirm = false })

-- Configure each area. A broken module is reported but doesn't stop the rest loading.
for _, mod in ipairs({
  'plugins.colorscheme',
  'plugins.editor',
  'plugins.telescope',
  'plugins.treesitter',
  'plugins.git',
  'plugins.lsp',
  'plugins.format',
  'plugins.lint',
  'plugins.debug',
  'plugins.markdown',
  'plugins.claude',
}) do
  local ok, err = pcall(require, mod)
  if not ok then
    vim.notify(('Error loading %s:\n%s'):format(mod, err), vim.log.levels.ERROR)
  end
end
