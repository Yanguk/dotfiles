vim.pack.add({ "https://github.com/marcocofano/excalidraw.nvim" }, { load = function() end })

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "Excalidraw",
  once = true,
  callback = function()
    vim.cmd.packadd("excalidraw.nvim")
    require("excalidraw").setup({ storage_dir = "~/vaults/yanguk/_excalidraw" })
  end,
})
