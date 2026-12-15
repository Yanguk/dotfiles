vim.pack.add({ "https://github.com/stevearc/aerial.nvim" }, { load = function() end })

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "Aerial*",
  once = true,
  callback = function()
    vim.cmd.packadd("aerial.nvim")
    require("aerial").setup({})
  end,
})

vim.keymap.set("n", "gO", "<cmd>AerialToggle!<CR>", { desc = "Symbol Aerial" })
