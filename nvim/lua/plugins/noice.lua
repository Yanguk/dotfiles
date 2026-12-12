return {
  "noice.nvim",
  src = "https://github.com/folke/noice.nvim",
  event = "DeferredUIEnter",
  after = function()
    require("noice").setup({
      messages = {
        view = "mini",
      },
      routes = {
        {
          filter = {
            event = "notify",
            any = {
              { find = "No information available" },
              { find = "Content is not an image." },
              { find = "Invalid buffer name!" },
            },
          },
          opts = {
            skip = true,
          },
        },
      },
    })
  end,
}
