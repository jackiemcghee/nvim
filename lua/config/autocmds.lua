-- Automatic behaviour.
local group = vim.api.nvim_create_augroup('user_autocmds', { clear = true })
local autocmd = function(event, opts)
  opts.group = group
  vim.api.nvim_create_autocmd(event, opts)
end

-- Briefly highlight yanked text. Motoko sets its own YankFlash colour; other colour
-- schemes use their search colour.
vim.api.nvim_set_hl(0, 'YankFlash', { link = 'IncSearch', default = true })
autocmd('TextYankPost', {
  callback = function() vim.hl.hl_op({ higroup = 'YankFlash' }) end,
})

-- Autosave when leaving a buffer or the editor loses focus.
-- Set vim.g.autosave = false to turn it off.
local function savable(buf)
  local bo = vim.bo[buf]
  return bo.buftype == '' and bo.modifiable and not bo.readonly and bo.modified
    and vim.api.nvim_buf_get_name(buf) ~= ''
end
autocmd({ 'FocusLost', 'BufLeave' }, {
  callback = function(ev)
    if vim.g.autosave == false then return end
    local bufs = ev.event == 'FocusLost' and vim.api.nvim_list_bufs() or { ev.buf }
    for _, buf in ipairs(bufs) do
      if vim.api.nvim_buf_is_loaded(buf) and savable(buf) then
        vim.api.nvim_buf_call(buf, function() vim.cmd('silent! update') end)
      end
    end
  end,
})

-- Pick up changes made outside Neovim.
autocmd({ 'FocusGained', 'TermClose', 'TermLeave' }, { command = 'checktime' })

-- Keep splits equal when the terminal is resized.
autocmd('VimResized', { command = 'tabdo wincmd =' })

-- Reopen files at the last cursor position.
autocmd('BufReadPost', {
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    local ft = vim.bo[ev.buf].filetype
    if ft ~= 'gitcommit' and mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close helper windows with q.
autocmd('FileType', {
  pattern = { 'help', 'qf', 'man', 'checkhealth', 'nvim-pack', 'lspinfo' },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = ev.buf, silent = true })
  end,
})

-- 'cursorlineopt' is "number" (see config/options.lua), but these lists have no line
-- numbers and use the cursor line to show the selected item, so highlight all of it there.
local full_cursorline = {
  DiffviewFiles = true, DiffviewFileHistory = true, ['gitsigns-diff'] = true, mason = true,
}
autocmd({ 'FileType', 'BufWinEnter' }, {
  callback = function(ev)
    if not full_cursorline[vim.bo[ev.buf].filetype] then return end
    for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
      vim.wo[win][0].cursorlineopt = 'both'
    end
  end,
})

-- Cleaner terminal buffers.
autocmd('TermOpen', {
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.signcolumn = 'no'
    vim.opt_local.list = false
  end,
})
