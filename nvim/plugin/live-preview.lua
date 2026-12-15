vim.pack.add({ "https://github.com/brianhuster/live-preview.nvim" }, { load = function() end })

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "LivePreview",
  once = true,
  callback = function()
    vim.cmd.packadd("live-preview.nvim")
    require("livepreview.config").set({
      browser = "open -a 'Google Chrome'",
    })
  end,
})
