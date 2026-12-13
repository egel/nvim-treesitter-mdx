-- MDX filetype settings
local M = {}

-- Reuse markdown's comment strings; MDX is markdown + JSX.
-- Inside JSX expressions, treesitter's `commentstring` integration
-- (nvim-treesitter context commentstring) can refine this per node.
vim.bo.commentstring = "<!-- %s -->"

-- Markdown-compatible options
vim.opt_local.wrap = true
vim.opt_local.linebreak = true

return M
