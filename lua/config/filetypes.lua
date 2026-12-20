-- Extra filename -> filetype rules (built-in vim.filetype). Patterns are Lua patterns
-- matched against the whole name.
vim.filetype.add({
  extension = {
    mdx = 'markdown',
  },
  filename = {
    ['README'] = 'markdown',
    ['CHANGELOG'] = 'markdown',
    ['.eslintrc.json'] = 'jsonc',
  },
  pattern = {
    ['Dockerfile%..*'] = 'dockerfile',
    ['.*%.dockerfile'] = 'dockerfile',
    ['tsconfig.*%.json'] = 'jsonc',
    ['jsconfig.*%.json'] = 'jsonc',
    ['docker%-compose.*%.ya?ml'] = 'yaml.docker-compose',
    ['compose.*%.ya?ml'] = 'yaml.docker-compose',
  },
})
