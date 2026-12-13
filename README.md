# nvim-treesitter-mdx

MDX (markdown + JSX) syntax support for Neovim, powered by tree-sitter.

Reuses the `markdown` tree-sitter parser and adds injection queries so
JSX expressions, JSX elements, `import`/`export` statements and
frontmatter are highlighted correctly inside `.mdx` files.

## Requirements

- Neovim >= 0.10
- tree-sitter parsers: `markdown`, `markdown_inline`, `javascript` (install via `:TSInstall`)

## Install

### lazy.nvim

```lua
{
  "egel/nvim-treesitter-mdx",
  config = function()
    require("mdx").setup()
  end,
}
```

### vim.pack

```lua
vim.pack.add({ "https://github.com/egel/nvim-treesitter-mdx" })
require("mdx").setup()
```

### luarocks

```sh
luarocks install nvim-treesitter-mdx
```

## Setup

```lua
require("mdx").setup({
  disable_default_queries = false, -- set true to ship only the module, no queries
})
```

## Status

Work in progress — see `tmp/PLAN.md` for the roadmap.
