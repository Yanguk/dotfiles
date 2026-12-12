return {
  "catppuccin",
  src = "https://github.com/catppuccin/nvim",
  lazy = false,
  priority = 1100,
  after = function()
    require("catppuccin").setup({
      flavour = "auto",
      background = { -- :h background
        light = "latte",
        dark = "mocha",
      },
      -- transparent_background = true,
      auto_integrations = true,
      lsp_styles = {
        underlines = {
          errors = { "undercurl" },
          warnings = { "undercurl" },
          hints = { "undercurl" },
          information = { "undercurl" },
          ok = { "undercurl" },
        },
      },
    })

    vim.cmd.colorscheme("catppuccin-nvim")
  end,
}
