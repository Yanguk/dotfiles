return {
  "ts-error-translator.nvim",
  src = "https://github.com/dmmulroy/ts-error-translator.nvim",
  ft = { "typescript", "typescriptreact" },
  after = function()
    require("ts-error-translator").setup({})
  end,
}
