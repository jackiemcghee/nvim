-- TypeScript / JavaScript (WebStorm-like inlay hints and import behaviour).
local inlay = {
  parameterNames = { enabled = 'literals', suppressWhenArgumentMatchesName = true },
  parameterTypes = { enabled = true },
  variableTypes = { enabled = false },
  propertyDeclarationTypes = { enabled = true },
  functionLikeReturnTypes = { enabled = true },
  enumMemberValues = { enabled = true },
}

return {
  settings = {
    vtsls = { autoUseWorkspaceTsdk = true }, -- use the project's TypeScript version
    typescript = {
      preferences = { importModuleSpecifier = 'shortest', preferTypeOnlyAutoImports = true },
      updateImportsOnFileMove = { enabled = 'always' },
      inlayHints = inlay,
    },
    javascript = {
      updateImportsOnFileMove = { enabled = 'always' },
      inlayHints = inlay,
    },
  },
}
