vim.pack.add({ "https://github.com/pwntester/octo.nvim" }, { load = function() end })

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "Octo",
  once = true,
  callback = function()
    vim.cmd.packadd("octo.nvim")
    require("octo").setup({
      picker = "snacks",
    })
  end,
})
