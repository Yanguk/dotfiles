return {
  "render-markdown.nvim",
  src = "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  ft = "markdown",
  after = function()
    require("render-markdown").setup({
      completions = { blink = { enabled = true } },
      anti_conceal = {
        enabled = false,
      },
    })
  end,
}
