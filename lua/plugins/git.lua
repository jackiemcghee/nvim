-- Git: gutter signs, inline blame and hunk actions (gitsigns), a full Git UI (Neogit,
-- Magit-style) and side-by-side diffs / file history (Diffview).

-- Gitsigns: changed lines in the sign column, blame for the current line.
require('gitsigns').setup({
  current_line_blame = true,
  current_line_blame_opts = { delay = 600, virt_text_pos = 'eol' },
  current_line_blame_formatter = '<author>, <author_time:%R> · <summary>',
  on_attach = function(buf)
    local gs = require('gitsigns')
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end

    -- Jump between changed blocks ("hunks") with Vim's diff keys ]c / [c.
    -- In a diff window they keep their built-in meaning.
    map('n', ']c', function()
      if vim.wo.diff then vim.cmd.normal({ ']c', bang = true }) else gs.nav_hunk('next') end
    end, 'Next hunk')
    map('n', '[c', function()
      if vim.wo.diff then vim.cmd.normal({ '[c', bang = true }) else gs.nav_hunk('prev') end
    end, 'Previous hunk')

    -- Act on the hunk under the cursor (or the selected lines)
    map('n', '<leader>hs', gs.stage_hunk, 'Stage hunk')
    map('n', '<leader>hr', gs.reset_hunk, 'Reset hunk')
    map('x', '<leader>hs', function() gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end, 'Stage lines')
    map('x', '<leader>hr', function() gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end, 'Reset lines')
    map('n', '<leader>hS', gs.stage_buffer, 'Stage file')
    map('n', '<leader>hR', gs.reset_buffer, 'Reset file')
    map('n', '<leader>hp', gs.preview_hunk_inline, 'Preview hunk')
    map('n', '<leader>hb', function() gs.blame_line({ full = true }) end, 'Blame line')
    map('n', '<leader>hB', gs.blame, 'Blame file')
    map('n', '<leader>tb', gs.toggle_current_line_blame, 'Toggle inline blame')

    -- "ih" text object: e.g. `dih` deletes the hunk, `vih` selects it
    map({ 'o', 'x' }, 'ih', gs.select_hunk, 'Hunk')
  end,
})

-- Diffview: review all changes, or a file's history, in one tab.
require('diffview').setup({
  enhanced_diff_hl = true,
  view = { merge_tool = { layout = 'diff3_mixed' } },
})

-- Neogit: status, staging, commits, branches, rebase, push/pull, stashes...
require('neogit').setup({
  kind = 'tab',
  graph_style = vim.g.have_nerd_font and 'unicode' or 'ascii',
  integrations = { diffview = true, telescope = true },
})

local map = function(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { desc = desc }) end
map('<leader>gg', '<cmd>Neogit<cr>', 'Git status (Neogit)')
map('<leader>gc', '<cmd>Neogit commit<cr>', 'Commit')
map('<leader>gl', '<cmd>Neogit log<cr>', 'Log')
map('<leader>gd', '<cmd>DiffviewOpen<cr>', 'Diff working tree')
map('<leader>gh', '<cmd>DiffviewFileHistory %<cr>', 'File history')
map('<leader>gH', '<cmd>DiffviewFileHistory<cr>', 'Project history')
map('<leader>gq', '<cmd>DiffviewClose<cr>', 'Close diff view')
