return {
  "todo-comments.nvim",
  src = "https://github.com/folke/todo-comments.nvim",
  event = "DeferredUIEnter",
  after = function()
    require("todo-comments").setup({})
  end,
}
