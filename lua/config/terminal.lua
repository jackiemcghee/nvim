-- Terminals in a bottom split (built-in :terminal).
--   toggle()  one reusable shell
--   run()     run a command with live output and input (used by the Rust "Run" lens)
local M = {}
local state = { buf = nil, win = nil }
local task = { buf = nil, win = nil, job = nil }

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

---Run a command in a bottom split. Running again stops the previous one and reuses its window.
---When the command ends the output stays; `q` closes it.
---@param cmd string[]
---@param opts? { cwd?: string, env?: table<string, string> }
function M.run(cmd, opts)
  opts = opts or {}
  if task.job then vim.fn.jobstop(task.job) end

  if task.win and vim.api.nvim_win_is_valid(task.win)
    and vim.api.nvim_win_get_buf(task.win) == task.buf then
    vim.api.nvim_set_current_win(task.win)
  else
    vim.cmd('botright split')
    vim.api.nvim_win_set_height(0, 15)
    task.win = vim.api.nvim_get_current_win()
  end

  local old = task.buf
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_win_set_buf(task.win, buf)
  if old and vim.api.nvim_buf_is_valid(old) then
    vim.api.nvim_buf_delete(old, { force = true })
  end
  task.buf = buf

  local env = opts.env
  if env and vim.tbl_isempty(env) then env = nil end
  task.job = vim.fn.jobstart(cmd, {
    term = true,
    cwd = opts.cwd,
    env = env,
    on_exit = function(job)
      if task.job == job then task.job = nil end
      -- Leave terminal mode, where the next key press would close the output.
      if vim.api.nvim_get_current_buf() == buf then vim.cmd.stopinsert() end
    end,
  })
  vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = buf, silent = true, desc = 'Close output' })
  vim.cmd.startinsert()
end

return M
