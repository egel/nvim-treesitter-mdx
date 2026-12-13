-- MDX filetype settings
local M = {}

-- Reuse markdown's comment strings; MDX is markdown + JSX.
-- Inside JSX expressions, treesitter's `commentstring` integration
-- (nvim-treesitter context commentstring) can refine this per node.
vim.bo.commentstring = "<!-- %s -->"

-- Markdown-compatible options
vim.opt_local.wrap = true
vim.opt_local.linebreak = true

-- Attach the treesitter parser with MDX injection queries.
-- `attach()` restarts the parser if the highlighter already attached, so
-- order relative to `vim.treesitter`'s autostart does not matter.
pcall(require("mdx").attach, vim.api.nvim_get_current_buf())

return M
