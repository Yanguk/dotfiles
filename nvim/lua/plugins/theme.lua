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
      -- auto_integrations 는 시작마다 설치된 플러그인을 훑으므로 직접 지정
      auto_integrations = false,
      integrations = {
        aerial = true,
        blink_cmp = { enabled = true },
        flash = true,
        gitsigns = true,
        grug_far = true,
        lsp_trouble = true,
        mini = { enabled = true },
        navic = { enabled = true },
        nvim_surround = true,
        octo = true,
        render_markdown = true,
        snacks = true,
        which_key = true,
      },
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
