return {
  "octo.nvim",
  src = "https://github.com/pwntester/octo.nvim",
  cmd = "Octo",
  after = function()
    require("octo").setup({
      picker = "snacks",
    })
  end,
}
