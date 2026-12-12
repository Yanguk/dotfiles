return {
  "hbac.nvim",
  src = "https://github.com/axkirillov/hbac.nvim",
  event = "DeferredUIEnter",
  after = function()
    require("hbac").setup()
  end,
}
