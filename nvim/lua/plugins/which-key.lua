return {
  "which-key.nvim",
  src = "https://github.com/folke/which-key.nvim",
  event = "DeferredUIEnter",
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Buffer Local Keymaps (which-key)",
    },
  },
  after = function()
    require("which-key").setup({})

    require("which-key").add({
      { "<leader>f", group = "Find / Format", mode = { "n", "x" } },
      { "<leader>ei", group = "Emoji insert", icon = "😊" },
      { "<leader>eit", icon = "👍" },
      { "<leader>eic", icon = "💥" },
      { "<leader>eir", icon = "🚀" },
      { "<leader>ca", icon = "📝" },
    })
  end,
}
