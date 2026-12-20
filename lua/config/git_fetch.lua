-- Background `git fetch` every 5 minutes for the project in the current directory.
-- Set vim.g.git_auto_fetch = false to turn it off.
local INTERVAL_MS = 5 * 60 * 1000

local function fetch()
  if vim.g.git_auto_fetch == false then return end
  local root = vim.fs.root(vim.fn.getcwd(), '.git')
  if not root then return end
  vim.system({ 'git', 'fetch', '--quiet' }, {
    cwd = root,
    env = { GIT_TERMINAL_PROMPT = '0' }, -- never hang waiting for a password
  })
end

local timer = vim.uv.new_timer()
if timer then
  timer:start(10 * 1000, INTERVAL_MS, vim.schedule_wrap(fetch))
end
