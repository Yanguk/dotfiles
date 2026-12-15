vim.pack.add({ "https://github.com/rafikdraoui/jj-diffconflicts" }, { load = function() end })

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "JJDiffConflicts",
  once = true,
  callback = function()
    vim.cmd.packadd("jj-diffconflicts")
  end,
})
