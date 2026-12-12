local js = {
  left = 'console.log("',
  right = '")',
  mid_var = '", ',
  right_var = ")",
}

return {
  "debugprint.nvim",
  src = "https://github.com/andrewferrier/debugprint.nvim",
  version = vim.version.range("*"),
  keys = {
    { "g?" },
    { "g?", mode = "v" },
    { "g?d", "<cmd>DeleteDebugPrints<CR>", desc = "Delete debug prints" },
  },
  after = function()
    require("debugprint").setup({
      print_tag = "DEBUG_💥",
      filetypes = {
        ["typescript"] = js,
        ["typescriptreact"] = js,
        ["tsx"] = js,
        ["javascript"] = js,
        ["javascriptreact"] = js,
        ["jsx"] = js,
      },
    })
  end,
}
