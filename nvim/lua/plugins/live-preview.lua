return {
  "live-preview.nvim",
  src = "https://github.com/brianhuster/live-preview.nvim",
  lazy = false,
  after = function()
    require("livepreview.config").set({
      browser = "open -a 'Google Chrome'",
    })
  end,
}
