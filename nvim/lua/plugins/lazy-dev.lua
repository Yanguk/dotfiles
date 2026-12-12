return {
  "lazydev.nvim",
  src = "https://github.com/folke/lazydev.nvim",
  ft = "lua",
  cmd = "LazyDev",
  after = function()
    require("lazydev").setup({
      library = {
        -- See the configuration section for more details
        -- Load luvit types when the `vim.uv` word is found
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    })
  end,
}
