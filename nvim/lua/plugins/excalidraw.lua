return {
  "excalidraw.nvim",
  src = "https://github.com/marcocofano/excalidraw.nvim",
  cmd = "Excalidraw",
  after = function()
    require("excalidraw").setup({ storage_dir = "~/vaults/yanguk/_excalidraw" })
  end,
}
