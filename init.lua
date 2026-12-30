-- ~/.config/nvim/init.lua
--
-- Entry point. Each module below does one job; open it to see or change that part.
--
--   lua/config/*      built-in Neovim behaviour (no plugins needed)
--   lua/plugins/*     third-party plugins, one file per area
--   after/lsp/*       per-server language-server settings (built-in vim.lsp.config)
--   after/ftplugin/*  per-language editor settings (tab size, wrap, ...)

-- Leader keys must be set before any mapping is defined.
vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

-- Set to false if your terminal font is not a Nerd Font (icons fall back to ASCII).
vim.g.have_nerd_font = true

-- Start with a blank slate. Set to true to restore each folder's last session (config/session.lua).
vim.g.auto_session = false

-- Built-in features
require('config.options')
require('config.filetypes')
require('config.diagnostics')
require('config.unused')
require('config.keymaps')
require('config.autocmds')
require('config.statusline')
require('config.gyaru')
require('config.roast')
require('config.session')
require('config.git_fetch')
require('config.lsp')

-- Plugins (installed and updated by the built-in vim.pack)
require('config.pack')
