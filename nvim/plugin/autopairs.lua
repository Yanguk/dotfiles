vim.pack.add({ "https://github.com/windwp/nvim-autopairs" }, { load = function() end })

vim.api.nvim_create_autocmd("InsertEnter", {
  once = true,
  callback = function()
    vim.cmd.packadd("nvim-autopairs")
    require("nvim-autopairs").setup({
      disable_filetype = { "markdown" },
    })
  end,
})
