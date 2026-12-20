-- Markdown: wrapped prose, keep trailing double-space line breaks, continue lists.
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.b.keep_trailing_whitespace = true

-- Enter / o continue a list item. In insert mode <C-t> / <C-d> indent / outdent it.
vim.bo.comments = 'b:- [ ],b:- [x],b:*,b:-,b:+,n:>'
vim.opt_local.formatoptions:append({ r = true, o = true })
