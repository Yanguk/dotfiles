return {
  "hunk.nvim",
  src = "https://github.com/julienvincent/hunk.nvim",
  cmd = "DiffEditor",
  after = function()
    require("hunk").setup({})
  end,
}
