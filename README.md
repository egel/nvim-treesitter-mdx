<div align="center">

<img src=".github/assets/banner.svg" alt="nvim-treesitter-mdx — MDX syntax support for Neovim, powered by tree-sitter" width="100%"/>

[![Neovim](https://img.shields.io/badge/Neovim%20%3E%3D%200.10-0e1525?style=flat-square&logo=neovim&logoColor=83d8a3)](https://neovim.io/)
[![License](https://img.shields.io/badge/License-Apache%202.0-0e1525?style=flat-square)](LICENSE)
[![Lua](https://img.shields.io/badge/Made%20with-Lua-0e1525?style=flat-square&logo=lua&logoColor=4fc3f7)](<>)

</div>

MDX (markdown + JSX) syntax support for Neovim, powered by tree-sitter.

Reuses the `markdown` tree-sitter parser and adds injection queries so
JSX expressions, JSX elements, `import`/`export` statements and
frontmatter are highlighted correctly inside `.mdx` files.

<!-- toc -->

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

## Features

- `*.mdx` → `mdx` filetype, parsed with the `markdown` tree-sitter parser
- JSX component blocks (`<Card>...</Card>`) and inline component tags
  (`<Link>`) highlighted as javascript
- `import` / `export` statements highlighted as javascript
- JSX expression containers (`{count}`) highlighted as javascript
- Code fences, yaml/toml frontmatter injected as usual in markdown
- Folding and section highlighting via the builtin markdown queries
- Plain `.md` buffers are completely unaffected (queries are applied
  per-buffer)

Required parsers: `markdown`, `markdown_inline` (highlighting) and
`javascript` (JSX). Optional: `html`, `yaml`, `toml`, `latex`.

Run `:checkhealth mdx` to verify your setup.

## Development

```sh
make test     # run the test suite (nvim -l tests/run.lua)
make lint     # luacheck
make format   # stylua
```

## License

Apache-2.0 — see [LICENSE](LICENSE).

## Status

Work in progress — see `tmp/PLAN.md` for the roadmap.
