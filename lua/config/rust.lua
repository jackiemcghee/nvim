-- What rust-analyzer's "Run" and "Debug" lenses do (put the cursor on the line below
-- them and press grl). Hooked up in after/lsp/rust_analyzer.lua.
local M = {}

-- JSON null arrives as vim.NIL.
local function value(v)
  if v ~= vim.NIL then return v end
end

---Run: `cargo run`/`cargo test` in a terminal split, with live output and input.
function M.run(command)
  local args = command.arguments[1].args
  vim.cmd('silent! wall') -- cargo builds what's on disk

  local cmd
  if value(args.program) then -- a "shell" runnable (non-Cargo projects)
    cmd = { args.program, unpack(value(args.args) or {}) }
  else
    cmd = { value(args.overrideCargo) or 'cargo', unpack(args.cargoArgs) }
    local extra = value(args.executableArgs) or {}
    if #extra > 0 then vim.list_extend(cmd, { '--', unpack(extra) }) end
  end
  require('config.terminal').run(cmd, { cwd = value(args.cwd), env = value(args.environment) })
end

---Start the debugger on a compiled program.
local function launch(program, args)
  require('dap').run({
    name = vim.fs.basename(program),
    type = 'codelldb',
    request = 'launch',
    program = program,
    args = value(args.executableArgs) or {},
    cwd = value(args.cwd),
    env = value(args.environment),
    terminal = 'integrated', -- the program gets its own split, so it can read input
    sourceLanguages = { 'rust' }, -- readable String, Vec, Option, ...
  })
end

---Debug: build without running, find the program cargo produced, then debug it.
function M.debug(command)
  local args = command.arguments[1].args
  if not value(args.cargoArgs) then
    vim.notify('Debug only supports Cargo projects', vim.log.levels.WARN)
    return
  end
  if vim.fn.executable('codelldb') == 0 then
    vim.notify('codelldb is not installed yet. See :Mason', vim.log.levels.ERROR)
    return
  end
  vim.cmd('silent! wall')

  local build = { value(args.overrideCargo) or 'cargo', unpack(args.cargoArgs) }
  local is_test = build[2] ~= 'run'
  if is_test then
    table.insert(build, 3, '--no-run')
  else
    build[2] = 'build'
  end

  local opts = { cwd = value(args.cwd), env = value(args.environment) }
  local json = vim.list_extend({ unpack(build) }, { '--message-format=json' })
  vim.notify('Building for debug…')
  vim.system(json, { cwd = opts.cwd, env = opts.env, text = true }, vim.schedule_wrap(function(res)
    if res.code ~= 0 then
      require('config.terminal').run(build, opts) -- again in a terminal, to show the errors
      return
    end
    local programs = {}
    for line in vim.gsplit(res.stdout, '\n', { trimempty = true }) do
      local ok, msg = pcall(vim.json.decode, line)
      if ok and type(msg) == 'table' and msg.reason == 'compiler-artifact'
        and value(msg.executable) and msg.profile.test == is_test then
        table.insert(programs, msg.executable)
      end
    end
    if #programs == 0 then
      vim.notify('Cargo built no program to debug', vim.log.levels.ERROR)
    elseif #programs == 1 then
      launch(programs[1], args)
    else
      vim.ui.select(programs, { prompt = 'Debug which program?', format_item = vim.fs.basename },
        function(choice) if choice then launch(choice, args) end end)
    end
  end))
end

return M
