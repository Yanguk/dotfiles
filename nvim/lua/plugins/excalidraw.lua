return {
  "excalidraw.nvim",
  src = "https://github.com/marcocofano/excalidraw.nvim",
  lazy = false,
  after = function()
    require("excalidraw").setup({ storage_dir = "~/vaults/yanguk/_excalidraw" })
  end,
}
