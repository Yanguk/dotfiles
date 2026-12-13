return {
  "hunk.nvim",
  src = "https://github.com/julienvincent/hunk.nvim",
  cmd = { "HunkDiffView", "HunkDiffEditor" },
  after = function()
    require("hunk").setup({})
  end,
}
