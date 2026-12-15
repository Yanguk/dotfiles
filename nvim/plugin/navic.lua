-- lspconfig.lua 의 LspAttach 보다 먼저 등록되므로 거기서 바로 require 할 수 있다
vim.pack.add({ "https://github.com/SmiteshP/nvim-navic" }, { load = function() end })

vim.api.nvim_create_autocmd("LspAttach", {
  once = true,
  callback = function()
    vim.cmd.packadd("nvim-navic")
    require("nvim-navic").setup({
      highlight = true,
    })
  end,
})
