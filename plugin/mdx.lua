if vim.g.loaded_nvim_treesitter_mdx then
  return
end
vim.g.loaded_nvim_treesitter_mdx = true

require("mdx").setup()
