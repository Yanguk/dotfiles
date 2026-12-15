vim.pack.add({ "https://github.com/folke/trouble.nvim" }, { load = function() end })

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "Trouble",
  once = true,
  callback = function()
    vim.cmd.packadd("trouble.nvim")
    require("trouble").setup({}) -- for default options, refer to the configuration section for custom setup.
  end,
})

vim.keymap.set(
  "n",
  "<leader>lx",
  "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
  { desc = "Buffer Diagnostics (Trouble)" }
)
vim.keymap.set("n", "<leader>lX", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
-- {
--   "<leader>cs",
--   "<cmd>Trouble symbols toggle focus=false<cr>",
--   desc = "Symbols (Trouble)",
-- },
-- {
--   "<leader>cl",
--   "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
--   desc = "LSP Definitions / references / ... (Trouble)",
-- },
-- {
--   "<leader>xL",
--   "<cmd>Trouble loclist toggle<cr>",
--   desc = "Location List (Trouble)",
-- },
-- {
--   "<leader>xQ",
--   "<cmd>Trouble qflist toggle<cr>",
--   desc = "Quickfix List (Trouble)",
-- },
vim.keymap.set(
  "n",
  "gd",
  "<cmd>Trouble lsp_definitions toggle focus=true auto_refresh=false<cr>",
  { desc = "LSP Definitions (Trouble)" }
)
vim.keymap.set(
  "n",
  "grr",
  "<cmd>Trouble lsp_references toggle focus=true auto_refresh=false<cr>",
  { desc = "LSP References (Trouble)" }
)
vim.keymap.set(
  "n",
  "gri",
  "<cmd>Trouble lsp_implementations toggle focus=true auto_refresh=false<cr>",
  { desc = "LSP Implementations (Trouble)" }
)
vim.keymap.set(
  "n",
  "grt",
  "<cmd>Trouble lsp_type_definition toggle focus=true auto_refresh=false<cr>",
  { desc = "LSP Type Definitions (Trouble)" }
)
