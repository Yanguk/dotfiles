vim.schedule(function()
  vim.pack.add({
    { src = "https://github.com/eero-lehtinen/oklch-color-picker.nvim", version = vim.version.range("*") },
  })

  ---@type oklch.Opts
  local opts = {
    highlight = {
      enabled = false,
    },
  }

  require("oklch-color-picker").setup(opts)

  -- One handed keymap recommended, you will be using the mouse
end)

vim.keymap.set("n", "<leader>cv", function()
  require("oklch-color-picker").pick_under_cursor()
end, { desc = "Open Color pick under cursor" })
vim.keymap.set("n", "<leader>co", function()
  require("oklch-color-picker").open_picker()
end, { desc = "Open Color picker" })
vim.keymap.set("n", "<leader>ch", function()
  require("oklch-color-picker").highlight.toggle()
end, { desc = "Toggle highlight" })
