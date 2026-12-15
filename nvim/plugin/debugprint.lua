local js = {
  left = 'console.log("',
  right = '")',
  mid_var = '", ',
  right_var = ")",
}

vim.schedule(function()
  vim.pack.add({ { src = "https://github.com/andrewferrier/debugprint.nvim", version = vim.version.range("*") } })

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
end)

vim.keymap.set("n", "g?d", "<cmd>DeleteDebugPrints<CR>", { desc = "Delete debug prints" })
