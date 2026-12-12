-- Use version for stability; omit to use `main` branch for the latest features

return {
  "nvim-surround",
  src = "https://github.com/kylechui/nvim-surround",
  version = vim.version.range("*"),
  event = "DeferredUIEnter",
  after = function()
    require("nvim-surround").setup({})
  end,
}
