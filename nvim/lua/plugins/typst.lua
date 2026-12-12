return {
  "typst-preview.nvim",
  src = "https://github.com/chomosuke/typst-preview.nvim",
  version = vim.version.range("1.*"),
  ft = "typst",
  after = function()
    require("typst-preview").setup({
      open_cmd = 'open -a "Google Chrome" %s',
    })
  end,
}
