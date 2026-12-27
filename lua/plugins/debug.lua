-- Debugging: nvim-dap, with codelldb (installed by Mason) for Rust.
-- Start from the "Debug" lens with grl; see config/rust.lua for how it's launched.
local dap = require('dap')
local widgets = require('dap.ui.widgets')

dap.adapters.codelldb = { type = 'executable', command = 'codelldb' }

-- The debugged program's own input and output, in a bottom split.
dap.defaults.fallback.terminal_win_cmd = 'botright 12new'

local sign = function(name, text, hl, line)
  vim.fn.sign_define(name, { text = text, texthl = hl, linehl = line or '', numhl = '' })
end
sign('DapBreakpoint', '●', 'DiagnosticError')
sign('DapBreakpointCondition', '◆', 'DiagnosticWarn')
sign('DapBreakpointRejected', '○', 'DiagnosticHint')
sign('DapLogPoint', '◆', 'DiagnosticInfo')
sign('DapStopped', '▶', 'DiagnosticOk', 'Visual')

-- Variables in a side panel: opens with the debugger, closes when it ends.
-- <CR> expands a value.
local scopes = widgets.sidebar(widgets.scopes, { width = 45 })
dap.listeners.after.event_initialized.user_scopes = function() scopes.open() end
dap.listeners.before.event_terminated.user_scopes = function() scopes.close() end
dap.listeners.before.event_exited.user_scopes = function() scopes.close() end
dap.listeners.before.disconnect.user_scopes = function() scopes.close() end

local map = function(lhs, rhs, desc, mode) vim.keymap.set(mode or 'n', lhs, rhs, { desc = desc }) end

map('<leader>db', dap.toggle_breakpoint, 'Toggle breakpoint')
map('<leader>dB', function()
  vim.ui.input({ prompt = 'Break when: ' }, function(cond)
    if cond and cond ~= '' then dap.set_breakpoint(cond) end
  end)
end, 'Conditional breakpoint')
map('<leader>dc', dap.continue, 'Continue')
map('<leader>dC', dap.run_to_cursor, 'Run to cursor')
map('<leader>do', dap.step_over, 'Step over')
map('<leader>di', dap.step_into, 'Step into')
map('<leader>dO', dap.step_out, 'Step out')
map('<leader>dt', dap.terminate, 'Stop debugging')
map('<leader>dv', scopes.toggle, 'Toggle variables')
map('<leader>dh', widgets.hover, 'Value under cursor', { 'n', 'x' })
map('<leader>dr', dap.repl.toggle, 'Toggle debug console')
