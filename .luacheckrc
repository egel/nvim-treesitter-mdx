-- Luacheck configuration for nvim-treesitter-mdx
std = "luajit"
cache = true

-- Neovim globals
globals = {
  "vim",
}

exclude_files = {
  -- test fixtures and queries are not Lua
  "tests/fixtures/*",
  "queries/*",
  "tmp/*",
}
