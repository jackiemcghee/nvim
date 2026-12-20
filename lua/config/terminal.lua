-- A single reusable terminal in a bottom split (built-in :terminal).
local M = {}
local state = { buf = nil, win = nil }

function M.toggle()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_hide(state.win)
    state.win = nil
    return
  end

  vim.cmd('botright split')
  vim.api.nvim_win_set_height(0, 15)
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    vim.api.nvim_win_set_buf(0, state.buf)
  else
    vim.cmd.terminal()
    state.buf = vim.api.nvim_get_current_buf()
    vim.bo[state.buf].buflisted = false
  end
  state.win = vim.api.nvim_get_current_win()
  vim.cmd.startinsert()
end

return M
