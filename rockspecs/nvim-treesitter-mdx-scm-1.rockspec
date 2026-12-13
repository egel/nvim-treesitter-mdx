rockspec_format = "3.0"
package = "nvim-treesitter-mdx"
version = "scm-1"
source = {
   url = "git+https://github.com/egel/nvim-treesitter-mdx",
}
description = {
   summary = "MDX (markdown + JSX) syntax support for Neovim using tree-sitter",
   detailed = [[
      MDX syntax support for Neovim, built on the markdown tree-sitter
      parser with per-buffer javascript/jsx injection queries.
      Highlights JSX component blocks and tags, import/export statements
      and expression containers inside .mdx files, without affecting
      plain markdown buffers.
   ]],
   homepage = "https://github.com/egel/nvim-treesitter-mdx",
   license = "Apache-2.0",
   labels = { "neovim", "mdx", "markdown", "jsx", "treesitter" },
}
dependencies = {
   "lua >= 5.1",
}
build = {
   type = "builtin",
}
