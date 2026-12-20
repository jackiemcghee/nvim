-- Lua, set up for editing this Neovim config.
return {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME, '${3rd}/luv/library' },
      },
      hint = { enable = true },
      telemetry = { enable = false },
    },
  },
}
