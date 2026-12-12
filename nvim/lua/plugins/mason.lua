return {
  "mason.nvim",
  src = "https://github.com/mason-org/mason.nvim",
  lazy = false,
  after = function()
    require("mason").setup({
      ui = {
        border = "rounded",
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    })
  end,
}
