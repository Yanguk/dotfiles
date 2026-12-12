return {
  "brianhuster/live-preview.nvim",
  dependencies = {
    "folke/snacks.nvim",
  },
  config = function()
    require("livepreview.config").set({
      browser = "open -a 'Google Chrome'",
    })
  end,
}
