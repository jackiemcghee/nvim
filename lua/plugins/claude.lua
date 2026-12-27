-- Claude Code inside Neovim (coder/claudecode.nvim).
--
-- Runs the `claude` CLI in a split and speaks the same protocol as Anthropic's VS Code
-- and JetBrains extensions: Claude sees your open files and current selection, and its
-- proposed edits open as a Neovim diff you accept or reject.
--
-- Needs the Claude Code CLI on your PATH (`claude --version` should work).
require('claudecode').setup({
  terminal = {
    provider = 'native', -- Neovim's built-in :terminal (no snacks.nvim needed)
    split_side = 'right',
    split_width_percentage = 0.35,
  },
  diff_opts = {
    layout = 'vertical',
    open_in_new_tab = false,
  },
})

local map = function(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { desc = desc }) end

map('n', '<leader>ac', '<cmd>ClaudeCode<cr>', 'Toggle Claude')
map('n', '<leader>af', '<cmd>ClaudeCodeFocus<cr>', 'Focus Claude')
map('n', '<leader>ar', '<cmd>ClaudeCode --resume<cr>', 'Resume a conversation')
map('n', '<leader>aC', '<cmd>ClaudeCode --continue<cr>', 'Continue last conversation')
map('n', '<leader>am', '<cmd>ClaudeCodeSelectModel<cr>', 'Pick model')
map('n', '<leader>ab', '<cmd>ClaudeCodeAdd %<cr>', 'Add current file to context')
map('x', '<leader>as', '<cmd>ClaudeCodeSend<cr>', 'Send selection to Claude')
map('n', '<leader>aa', '<cmd>ClaudeCodeDiffAccept<cr>', 'Accept proposed change')
map('n', '<leader>ad', '<cmd>ClaudeCodeDiffDeny<cr>', 'Reject proposed change')

-- In Oil, <leader>as adds the file under the cursor to Claude's context.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('user_claudecode', { clear = true }),
  pattern = 'oil',
  callback = function(ev)
    vim.keymap.set('n', '<leader>as', '<cmd>ClaudeCodeTreeAdd<cr>', { buffer = ev.buf, desc = 'Add file to Claude' })
  end,
})
