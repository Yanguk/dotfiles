return {
  "jjui.nvim",
  src = "https://github.com/HotThoughts/jjui.nvim",
  cmd = { "JJUI", "JJUICurrentFile", "JJUIFilter", "JJUIFilterCurrentFile", "JJConfig" },
  keys = {
    { "<leader>jj", "<cmd>JJUI<cr>", desc = "JJUI" },
    { "<leader>jc", "<cmd>JJUICurrentFile<cr>", desc = "JJUI (current file)" },
    { "<leader>jl", "<cmd>JJUIFilter<cr>", desc = "JJUI Log" },
    { "<leader>jf", "<cmd>JJUIFilterCurrentFile<cr>", desc = "JJUI Log (current file)" },
  },
  after = function()
    require("jjui").setup({})
  end,
}
