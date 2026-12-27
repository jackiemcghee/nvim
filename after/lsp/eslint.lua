-- ESLint. Fixes are applied on save by plugins/format.lua (source.fixAll.eslint).
return {
  settings = {
    workingDirectory = { mode = 'auto' },
    problems = { shortenToSingleLine = false },
  },
}
