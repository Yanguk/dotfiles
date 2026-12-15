vim.schedule(function()
  vim.pack.add({ "https://github.com/MagicDuck/grug-far.nvim" })

  require("grug-far").setup({})
end)

vim.keymap.set("n", "<leader>S", "<cmd>lua require('grug-far').open({ transient = true })<CR>", { desc = "open Grug" })
vim.keymap.set(
  "n",
  "<leader>sw",
  "<cmd>lua require('grug-far').open({ prefills = { search = vim.fn.expand('<cword>') } })<CR>",
  { desc = "Search current word" }
)
vim.keymap.set(
  "v",
  "<leader>sw",
  "<cmd>lua require('grug-far').with_visual_selection({ prefills = { paths = vim.fn.expand('%') } })<CR>",
  { desc = "Search current word" }
)
vim.keymap.set(
  "n",
  "<leader>sp",
  "<cmd>lua require('grug-far').open({ prefills = { paths = vim.fn.expand('%') } })<CR>",
  { desc = "Search on current file" }
)
