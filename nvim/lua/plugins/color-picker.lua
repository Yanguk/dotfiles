return {
  "oklch-color-picker.nvim",
  src = "https://github.com/eero-lehtinen/oklch-color-picker.nvim",
  version = vim.version.range("*"),
  event = "DeferredUIEnter",
  keys = {
    {
      "<leader>cv",
      function()
        require("oklch-color-picker").pick_under_cursor()
      end,
      desc = "Open Color pick under cursor",
    },
    {
      "<leader>co",
      function()
        require("oklch-color-picker").open_picker()
      end,
      desc = "Open Color picker",
    },
    {
      "<leader>ch",
      function()
        require("oklch-color-picker").highlight.toggle()
      end,
      desc = "Toggle highlight",
    },
  },
  after = function()
    ---@type oklch.Opts
    local opts = {
      highlight = {
        enabled = false,
      },
    }

    require("oklch-color-picker").setup(opts)

    -- One handed keymap recommended, you will be using the mouse
  end,
}
