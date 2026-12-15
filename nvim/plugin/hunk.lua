vim.pack.add({ "https://github.com/julienvincent/hunk.nvim" }, { load = function() end })

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "HunkDiff*",
  once = true,
  callback = function()
    vim.cmd.packadd("hunk.nvim")
    require("hunk").setup({})
  end,
})
