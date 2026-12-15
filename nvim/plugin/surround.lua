-- Use version for stability; omit to use `main` branch for the latest features

vim.schedule(function()
  vim.pack.add({ { src = "https://github.com/kylechui/nvim-surround", version = vim.version.range("*") } })

  require("nvim-surround").setup({})
end)
