---@brief [[
--- nvim-treesitter-mdx: MDX (markdown + JSX) syntax support for Neovim,
--- built on the markdown tree-sitter parser with javascript/jsx injections.
---@brief ]]
---@tag nvim-treesitter-mdx

local M = {}

---@class mdx.Config
---@field disable_default_queries? boolean Skip installing bundled query files (use your own)

---@type mdx.Config
M.config = {
  disable_default_queries = false,
}

---Register the `mdx` filetype with the markdown treesitter parser and
---make our query directory available on the runtimepath.
---@param opts? mdx.Config
function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})

  -- Reuse the markdown parser for mdx buffers.
  pcall(vim.treesitter.language.register, "markdown", "mdx")

  return M.config
end

return M
