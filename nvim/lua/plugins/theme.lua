return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1100,
  opts = {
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
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)

    vim.cmd.colorscheme("catppuccin-nvim")
  end,
}
