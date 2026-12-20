-- Rust (RustRover-like): Clippy on save, all features, proc macros, rich inlay hints.
return {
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
