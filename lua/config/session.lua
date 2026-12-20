-- Restore the last session per project.
-- Opening `nvim` with no file arguments in a folder restores that folder's windows and
-- buffers; quitting saves them. Set vim.g.auto_session = false to turn it off.
local dir = vim.fn.stdpath('state') .. '/sessions'

local function session_file()
  local cwd = vim.fn.getcwd()
  local ok, slug = pcall(vim.fs.slug, cwd) -- vim.fs.slug is new in 0.13
  if not ok or type(slug) ~= 'string' then slug = cwd:gsub('[/\\:]', '%%') end
  return dir .. '/' .. slug .. '.vim'
end

local function enabled()
  return vim.g.auto_session ~= false
    and vim.fn.argc(-1) == 0
    and not vim.g.started_with_stdin
    and vim.fn.getcwd() ~= vim.env.HOME
end

local group = vim.api.nvim_create_augroup('user_session', { clear = true })

vim.api.nvim_create_autocmd('StdinReadPre', {
  group = group,
  callback = function() vim.g.started_with_stdin = true end,
})

vim.api.nvim_create_autocmd('VimEnter', {
  group = group,
  nested = true, -- so filetype, LSP and tree-sitter start for restored buffers
  callback = function()
    if not enabled() then return end
    local file = session_file()
    if vim.fn.filereadable(file) == 1 then
      vim.cmd('silent! source ' .. vim.fn.fnameescape(file))
    end
  end,
})

vim.api.nvim_create_autocmd('VimLeavePre', {
  group = group,
  callback = function()
    if not enabled() then return end
    -- Only save if at least one real file is open.
    local has_file = vim.iter(vim.api.nvim_list_bufs()):any(function(b)
      return vim.bo[b].buflisted and vim.bo[b].buftype == '' and vim.api.nvim_buf_get_name(b) ~= ''
    end)
    if not has_file then return end
    vim.fn.mkdir(dir, 'p')
    vim.cmd('mksession! ' .. vim.fn.fnameescape(session_file()))
  end,
})
