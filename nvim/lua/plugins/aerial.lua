return {
  "aerial.nvim",
  src = "https://github.com/stevearc/aerial.nvim",
  keys = {
    { "gO", "<cmd>AerialToggle!<CR>", desc = "Symbol Aerial" },
  },
  after = function()
    require("aerial").setup({})
  end,
}
