return {
  "nvim-autopairs",
  src = "https://github.com/windwp/nvim-autopairs",
  event = "InsertEnter",
  after = function()
    require("nvim-autopairs").setup({
      disable_filetype = { "markdown" },
    })
  end,
}
