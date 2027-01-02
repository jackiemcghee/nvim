-- Editor options. See `:help option-list` for any of these.
local opt = vim.opt

-- Appearance
opt.number = true
opt.relativenumber = true -- with 'number' on, the current line shows its real number
opt.cursorline = true -- needed for the current line number to get its own colour...
opt.cursorlineopt = 'number' -- ...but highlight only the number, not the whole line
opt.signcolumn = 'yes' -- always reserve space for signs (files have their own layout: config/gutter.lua)
opt.termguicolors = true
opt.winborder = 'rounded' -- borders on all floating windows (hover, diagnostics, ...)
opt.laststatus = 3 -- one global statusline
opt.showmode = false -- the statusline shows the mode
opt.pumheight = 15
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.smoothscroll = true
opt.fillchars = { eob = ' ', diff = '╱' }

-- Show trailing spaces and non-breaking spaces; tabs display as plain blank space
opt.list = true
opt.listchars = { tab = '  ', trail = '·', nbsp = '␣', extends = '›', precedes = '‹' }

-- Indentation (per-language overrides live in after/ftplugin/)
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = -1 -- follow shiftwidth
opt.shiftround = true
opt.smartindent = true
opt.breakindent = true

-- Wrapping: off for code; Markdown turns it on in after/ftplugin/markdown.lua
opt.wrap = false
opt.linebreak = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = 'split' -- live preview of :substitute

-- Splits
opt.splitright = true
opt.splitbelow = true
opt.splitkeep = 'screen'

-- Files
opt.undofile = true
opt.swapfile = false
opt.confirm = true -- ask instead of failing on :q with unsaved changes
opt.autowriteall = true
opt.autoread = true -- 0.13 uses file watchers, so outside changes show up immediately

-- Completion (built-in LSP completion; see config/lsp.lua)
opt.completeopt = { 'menuone', 'noselect', 'popup', 'fuzzy' }
opt.shortmess:append('c')

-- Folding: tree-sitter based, everything open by default
opt.foldmethod = 'expr'
opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
opt.foldtext = ''
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Timing
opt.updatetime = 250 -- CursorHold (document highlight, blame) fires sooner
opt.timeoutlen = 400

-- Mouse and clipboard
opt.mouse = 'a'
-- Share the system clipboard. Needs wl-clipboard (Wayland) or xclip (X11).
-- Scheduled because it can slow startup.
vim.schedule(function()
  opt.clipboard = 'unnamedplus'
end)

-- Sessions (see config/session.lua)
opt.sessionoptions = { 'buffers', 'curdir', 'folds', 'help', 'tabpages', 'winsize' }
