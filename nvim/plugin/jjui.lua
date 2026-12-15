vim.pack.add({ "https://github.com/HotThoughts/jjui.nvim" }, { load = function() end })

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "JJ{UI*,Config}",
  once = true,
  callback = function()
    vim.cmd.packadd("jjui.nvim")
    require("jjui").setup({})
  end,
})

vim.keymap.set("n", "<leader>jj", "<cmd>JJUI<cr>", { desc = "JJUI" })
vim.keymap.set("n", "<leader>jc", "<cmd>JJUICurrentFile<cr>", { desc = "JJUI (current file)" })
vim.keymap.set("n", "<leader>jl", "<cmd>JJUIFilter<cr>", { desc = "JJUI Log" })
vim.keymap.set("n", "<leader>jf", "<cmd>JJUIFilterCurrentFile<cr>", { desc = "JJUI Log (current file)" })
