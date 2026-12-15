vim.schedule(function()
  vim.pack.add({ "https://github.com/folke/which-key.nvim" })

  require("which-key").setup({})

  require("which-key").add({
    { "<leader>f", group = "Find / Format", mode = { "n", "x" } },
  })
end)

vim.keymap.set("n", "<leader>?", function()
  require("which-key").show({ global = false })
end, { desc = "Buffer Local Keymaps (which-key)" })
