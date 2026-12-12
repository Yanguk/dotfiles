return {
  "nvim-ts-autotag",
  src = "https://github.com/windwp/nvim-ts-autotag",
  ft = { "typescript", "javascript", "javascriptreact", "typescriptreact", "html", "markdown" },
  after = function()
    require("nvim-ts-autotag").setup({})
  end,
}
