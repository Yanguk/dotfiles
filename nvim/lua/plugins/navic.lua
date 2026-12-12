return {
  "nvim-navic",
  src = "https://github.com/SmiteshP/nvim-navic",
  event = "LspAttach",
  after = function()
    require("nvim-navic").setup({
      highlight = true,
    })
  end,
}
