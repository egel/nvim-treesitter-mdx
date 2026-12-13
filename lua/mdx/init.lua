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

-- Cached injection query texts, keyed by tree language.
---@type table<string, string>|nil
M._injections = nil

---Read an injection query file shipped with this plugin.
---@param name string File name under `queries/mdx/`
---@return string? content
local function read_query(name)
  local paths = vim.api.nvim_get_runtime_file("queries/mdx/" .. name, false)
  if #paths == 0 then
    return nil
  end
  return table.concat(vim.fn.readfile(paths[1]), "\n")
end

---Load and cache the bundled injection queries.
---@return table<string, string> Map from tree language to injection query text
function M._load_injections()
  if M._injections then
    return M._injections
  end
  M._injections = {}
  local markdown = read_query("injections.scm")
  if markdown then
    M._injections.markdown = markdown
  end
  local inline = read_query("injections-markdown_inline.scm")
  if inline then
    M._injections.markdown_inline = inline
  end
  return M._injections
end

---Options passed to `vim.treesitter.get_parser()` for mdx buffers.
---@return { injections: table<string, string> }
function M.parser_opts()
  return { injections = M._load_injections() }
end

---Attach MDX parsing to a buffer.
---Must run before the treesitter highlighter attaches, so we stop any
---existing parser, create one with our per-buffer injections, and restart.
---@param bufnr? integer Buffer number (default: current)
function M.attach(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if M.config.disable_default_queries then
    return
  end
  if not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  pcall(vim.treesitter.stop, bufnr)
  local ok, parser = pcall(vim.treesitter.get_parser, bufnr, "markdown", M.parser_opts())
  if not ok or not parser then
    return
  end
  pcall(vim.treesitter.start, bufnr, "markdown")
end

---Register the `mdx` filetype with the markdown treesitter parser.
---@param opts? mdx.Config
function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})

  -- Reuse the markdown parser for mdx buffers.
  pcall(vim.treesitter.language.register, "markdown", "mdx")

  return M.config
end

return M
