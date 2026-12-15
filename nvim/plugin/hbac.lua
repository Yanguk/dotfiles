vim.schedule(function()
  vim.pack.add({ "https://github.com/axkirillov/hbac.nvim" })

  require("hbac").setup()
end)
