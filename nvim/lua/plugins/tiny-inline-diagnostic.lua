return {
  "tiny-inline-diagnostic.nvim",
  src = "https://github.com/rachartier/tiny-inline-diagnostic.nvim",
  event = "DeferredUIEnter",
  after = function()
    require("tiny-inline-diagnostic").setup({})
  end,
}
