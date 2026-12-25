-- Rust (RustRover-like): Clippy on save, all features, proc macros, rich inlay hints.
return {
  -- The Run and Debug lenses. Set here because these take priority over nvim-lspconfig's
  -- own Run, which freezes Neovim until the program ends.
  commands = {
    ['rust-analyzer.runSingle'] = function(command) require('config.rust').run(command) end,
    ['rust-analyzer.debugSingle'] = function(command) require('config.rust').debug(command) end,
  },
  settings = {
    ['rust-analyzer'] = {
      check = { command = 'clippy' },
      cargo = { allFeatures = true, buildScripts = { enable = true } },
      procMacro = { enable = true },
      imports = { granularity = { group = 'module' }, prefix = 'crate' },
      inlayHints = {
        lifetimeElisionHints = { enable = 'skip_trivial', useParameterNames = true },
        closureReturnTypeHints = { enable = 'always' },
        chainingHints = { enable = true },
        parameterHints = { enable = true },
        typeHints = { enable = true },
      },
      completion = { autoimport = { enable = true }, postfix = { enable = true } },
    },
  },
}
