return {
  "hbac.nvim",
  src = "https://github.com/axkirillov/hbac.nvim",
  lazy = false,
  after = function()
    require("hbac").setup()
  end,
}
