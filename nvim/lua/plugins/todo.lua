return {
  "todo-comments.nvim",
  src = "https://github.com/folke/todo-comments.nvim",
  lazy = false,
  after = function()
    require("todo-comments").setup({})
  end,
}
