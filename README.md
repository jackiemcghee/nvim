# Neovim 0.13 config

A modular config that uses built-in Neovim features first and adds plugins only where
they clearly do the job better. The colour scheme is Motoko (KDE Breeze Dark
backgrounds with Nordic-derived text colours, in `colors/motoko.lua`) and the key bindings
follow Vim and Neovim conventions.

Leader is **Space**. Press it and wait: which-key lists every binding under it.

## Custom key bindings for third-party plugins

These are the bindings this config defines. Each plugin's own defaults are listed after
the table where they matter.

### Telescope (finder): `lua/plugins/telescope.lua`

| Key | Mode | Action |
| --- | --- | --- |
| `<leader><space>` | n | Open buffers |
| `<leader>ff` | n | Find files (includes hidden files; ignores `.git`, `node_modules`, `target`, `dist`, ...) |
| `<leader>fg` | n | Live grep in project |
| `<leader>fw` | n | Grep word under cursor |
| `<leader>f/` | n | Fuzzy search in current buffer |
| `<leader>fo` | n | Recent files |
| `<leader>fc` | n | Commands |
| `<leader>fh` | n | Help tags |
| `<leader>fk` | n | Key bindings |
| `<leader>fr` | n | Resume last search |
| `<leader>fd` | n | Diagnostics |
| `<leader>fs` | n | LSP symbols in file |
| `<leader>fS` | n | LSP symbols in project |
| `<leader>gb` | n | Git branches |
| `<leader>gs` | n | Git changed files |
| `<Esc>` | i (in picker) | Close the picker at once |

LSP navigation also opens in Telescope when an LSP server is attached
(`lua/config/lsp.lua`). These keys are Neovim's own defaults, redirected to Telescope:

| Key | Action |
| --- | --- |
| `gd` | Definitions |
| `grr` | References |
| `gri` | Implementations |
| `grt` | Type definitions |
| `gO` | Document symbols |

Telescope defaults inside a picker: `<C-n>`/`<C-p>` move, `<CR>` opens, `<C-x>`/`<C-v>`/`<C-t>`
open in a split, a vertical split or a tab, and `<C-q>` sends the results to quickfix.

### gitsigns (changes in the gutter, blame): `lua/plugins/git.lua`

These work in any buffer inside a Git repository.

| Key | Mode | Action |
| --- | --- | --- |
| `]c` / `[c` | n | Next / previous hunk (Vim's normal `]c`/`[c` inside diff windows) |
| `<leader>hs` | n | Stage hunk |
| `<leader>hs` | x | Stage selected lines |
| `<leader>hr` | n | Reset hunk |
| `<leader>hr` | x | Reset selected lines |
| `<leader>hS` | n | Stage whole file |
| `<leader>hR` | n | Reset whole file |
| `<leader>hp` | n | Preview hunk inline |
| `<leader>hb` | n | Blame current line (full commit) |
| `<leader>hB` | n | Blame whole file |
| `<leader>tb` | n | Toggle inline blame |
| `ih` | o, x | Hunk text object (`dih`, `vih`, ...) |

### Neogit and Diffview (Git UI): `lua/plugins/git.lua`

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>gg` | n | Neogit status (stage, commit, push, pull, rebase, stash, ...) |
| `<leader>gc` | n | Neogit commit |
| `<leader>gl` | n | Neogit log |
| `<leader>gd` | n | Diffview: working tree vs index |
| `<leader>gh` | n | Diffview: history of current file |
| `<leader>gH` | n | Diffview: history of project |
| `<leader>gq` | n | Close Diffview |

Inside Neogit, press `?` for its own keys (`s` stage, `u` unstage, `c` commit, `P` push,
`p` pull, `d` diff in Diffview, ...).

### Oil (file explorer): `lua/plugins/editor.lua`

| Key | Mode | Action |
| --- | --- | --- |
| `-` | n | Open parent directory of current file |
| `<leader>e` | n | Toggle Oil in a floating window |
| `q` | n (in Oil) | Close Oil |

Oil works like a normal buffer: rename by editing a line, delete with `dd`, create by
typing a new line, then `:w` to apply. `<CR>` opens, `-` goes up, `g?` shows help.

### conform.nvim (formatting): `lua/plugins/format.lua`

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>cf` | n, x | Format buffer / selection |
| `<leader>tf` | n | Toggle format on save |

### nvim-dap (debugging): `lua/plugins/debug.lua`

Set a breakpoint, then put the cursor on the line below a Rust `Run | Debug` lens, press
`grl` and pick Debug. Variables open in a side panel, where `<CR>` expands a value.

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>db` | n | Toggle breakpoint |
| `<leader>dB` | n | Conditional breakpoint |
| `<leader>dc` | n | Continue |
| `<leader>dC` | n | Run to cursor |
| `<leader>do` | n | Step over |
| `<leader>di` | n | Step into |
| `<leader>dO` | n | Step out |
| `<leader>dt` | n | Stop debugging |
| `<leader>dv` | n | Toggle variables panel |
| `<leader>dh` | n, x | Show value under cursor / selection |
| `<leader>dr` | n | Toggle debug console |

### treesitter-context: `lua/plugins/treesitter.lua`

The sticky header is off; `:TSContext toggle` turns it on until you quit.

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>cu` | n | Jump up to the enclosing function/class (takes a count) |

### render-markdown: `lua/plugins/markdown.lua`

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>mp` | n | Toggle rendered Markdown |

### claudecode.nvim (Claude Code): `lua/plugins/claude.lua`

This runs the `claude` CLI in a right-hand split. It uses Neovim's built-in terminal.
Claude sees your open files and current selection. When it proposes an edit, the edit
opens as a side-by-side diff.

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>ac` | n | Toggle Claude |
| `<leader>af` | n | Focus Claude |
| `<leader>ar` | n | Resume a past conversation |
| `<leader>aC` | n | Continue the last conversation |
| `<leader>am` | n | Pick a model |
| `<leader>ab` | n | Add current file to Claude's context |
| `<leader>as` | x | Send selection to Claude |
| `<leader>as` | n (in Oil) | Add file under cursor to Claude's context |
| `<leader>aa` | n | Accept Claude's proposed change (in its diff) |
| `<leader>ad` | n | Reject Claude's proposed change |
| `<leader>aR` | n, x | Roast the file / selection in a split on the right, with fixes (`:Roast`, in `lua/config/roast.lua`) |
| `<leader>aB` | n, x | Roast battle: Kirara roasts, Momo defends, Kirara has the last word (`:Roast!`) |

In a roast, `<CR>` jumps to the code a point is about and `q` closes it (and cancels it if
it's still running). A battle makes three Claude calls, so it's slower than a plain roast.

Kirara keeps a grudge book per project, so she notices repeat offences, and a running score
against Momo. `:Grudges` shows both and `:Grudges!` burns the current project's book. They
live in `~/.local/state/nvim/gyaru.json` (`lua/config/grudges.lua`).

Kirara and Momo speak in emoticons and kaomoji, not icons, using characters that Iosevka
Term has (other fonts may be missing a few). The exception is the knife in the statusline,
which is a Nerd Font glyph and stays that way.

This needs the Claude Code CLI installed: `claude --version` should work in your shell.

### Plugin defaults worth knowing (not changed by this config)

- **mini.surround:** `sa` add, `sd` delete, `sr` replace a surrounding. For example,
  `saiw"` quotes a word and `sr"'` swaps double quotes for single.
- **mini.ai:** extra text objects such as `a`/`i` + `f` (function call), `a` (argument)
  and `q` (quote). For example, `cia` changes an argument.
- **mini.pairs:** closes brackets and quotes as you type.
- **nvim-ts-autotag:** closes and renames HTML/JSX tags as you type.

## Custom key bindings for built-in features

| Key | Mode | Action | File |
| --- | --- | --- | --- |
| `<Esc>` | n | Clear search highlight | `config/keymaps.lua` |
| `<C-h/j/k/l>` | n | Move between windows | `config/keymaps.lua` |
| `<leader>bd` | n | Close buffer | `config/keymaps.lua` |
| `<leader>bo` | n | Close other buffers | `config/keymaps.lua` |
| `<` / `>` | v | Indent and keep selection | `config/keymaps.lua` |
| `J` / `K` | v | Move selection down / up | `config/keymaps.lua` |
| `<leader>cd` | n | Diagnostics for current line | `config/keymaps.lua` |
| `<leader>xq` | n | All diagnostics to quickfix | `config/keymaps.lua` |
| `<leader>tw` | n | Toggle wrap | `config/keymaps.lua` |
| `<leader>tv` | n | Toggle inline diagnostic text | `config/keymaps.lua` |
| `<leader>th` | n | Toggle inlay hints | `config/lsp.lua` |
| `grl` | n | Run code lens (Rust: Run opens a terminal split, `q` closes it) | `config/lsp.lua` |
| `gD` | n | Go to declaration | `config/lsp.lua` |
| `<leader>tt` | n | Toggle terminal (bottom split) | `config/keymaps.lua` |
| `<Esc><Esc>` | t | Leave terminal mode | `config/keymaps.lua` |
| `q` | n | Close help, quickfix, man and checkhealth windows | `config/autocmds.lua` |

### Neovim defaults this config relies on

- **LSP:** `K` hover, `grn` rename, `gra` code action, `[d`/`]d` diagnostics,
  `<C-s>` (insert) signature help.
- **Completion:** it pops up as you type. `<C-n>`/`<C-p>` move through the list,
  `<C-y>` accepts, `<C-e>` closes and `<C-x><C-o>` opens it on demand. `<Tab>`/`<S-Tab>`
  jump between snippet fields.
- **Markdown lists:** `<CR>` and `o` continue a list item; `<C-t>`/`<C-d>` in insert mode
  indent and outdent it.
- **Lists and buffers:** `[b`/`]b` move through buffers and `[q`/`]q` through quickfix.
  `gc` comments.
- **Multiple cursors (new in 0.13):** `Q` adds a cursor. `Q` no longer replays a macro;
  use `@@` for that. See `:help multicursor`.

## Installing the dependencies

```sh
bash ~/.config/nvim/scripts/install-deps.sh
```

This installs the following:
- ripgrep and fd (for Telescope)
- the clipboard tools
- rustup with rust-analyzer, clippy and rustfmt
- Node.js LTS through your nvm
- the **JetBrains Mono NL Nerd Font**, into `~/.local/share/fonts`

Go is not installed here: `~/bin/debsetup` installs the latest release from the official
tarball into `/usr/local/go`. gopls and golangci-lint need `go` on your `PATH`.

Afterwards, set your terminal's font to *JetBrainsMono NL Nerd Font*. If you don't want
a Nerd Font, set `vim.g.have_nerd_font = false` in `init.lua` instead.

On the first `nvim` start, the plugins are cloned. Mason then installs the language
servers, formatters, linters and the `tree-sitter` CLI in the background (`:Mason` shows
progress). Restart Neovim once it has finished so the tree-sitter parsers can be built.

## Layout

| Path | What it does |
| --- | --- |
| `init.lua` | Entry point and leader key. Loads the modules below in order. |
| `lua/config/` | Built-in behaviour: options, key bindings, autocommands, LSP, diagnostics, Doom-style statusline, sessions, terminal and background `git fetch`. |
| `lua/config/pack.lua` | **The plugin list.** Uses the built-in `vim.pack`. |
| `lua/plugins/` | Setup for each plugin area, one file per area. |
| `lua/plugins/lsp.lua` | **The list of servers, formatters and linters to install** (via Mason). |
| `after/lsp/<server>.lua` | Settings for each language server. |
| `after/ftplugin/<lang>.lua` | Per-language editor settings. |
| `scripts/install-deps.sh` | Installs the system dependencies. |

## Common changes

- **Add a language:** add its Mason package to `tools` in `lua/plugins/lsp.lua`. Then
  optionally add `after/lsp/<server>.lua`, a formatter in `lua/plugins/format.lua` and a
  parser in `lua/plugins/treesitter.lua`.
- **Add a plugin:** add its URL to `vim.pack.add` in `lua/config/pack.lua`, then
  configure it in a file under `lua/plugins/`.
- **Update plugins:** run `:PackUpdate`. Commit `nvim-pack-lock.json` to keep versions
  the same on every machine.
- **Restyle the statusline:** it's built-in, in `lua/config/statusline.lua`. Its colours
  are read from whatever colour scheme is loaded, through the `M.tokens` list at the top
  of that file, so they change with it. To change which colour a part uses, edit that
  token's highlight groups.
- **Switch colour scheme:** Motoko is the default; Everforest, Nord and Nordic are
  installed too. Try one with `:colorscheme everforest`, `:colorscheme nord` or
  `:colorscheme nordic`, or browse them all with
  `:Telescope colorscheme`. To make one the default, change the last line of
  `lua/plugins/colorscheme.lua`.
- **Change Motoko's colours:** edit the palette (`p`) at the top of `colors/motoko.lua`,
  or a single highlight group below it. The editor itself has no background, so the
  terminal's shows through; for a solid one, set `bg = p.view` on `Normal` and `NormalNC`
  there. Motoko is standalone: it needs no plugins.
- **Make unused code brighter or dimmer:** change `AMOUNT` at the top of
  `lua/config/unused.lua` (1 is full colour).
- **Change the Everforest contrast:** set `vim.g.everforest_background` to `'hard'` or
  `'soft'` in `lua/plugins/colorscheme.lua`.
- **Turn things off:** set any of these to `false`: `vim.g.gyaru`, `vim.g.autosave`,
  `vim.g.git_auto_fetch` or `vim.g.autoformat`.
- **Restore sessions:** off by default, so `nvim` starts blank. Set `vim.g.auto_session = true`
  in `init.lua` to reopen each folder's last files.
