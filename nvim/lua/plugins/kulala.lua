return {
  "kulala.nvim",
  src = "https://github.com/mistweaverco/kulala.nvim",
  ft = { "http", "rest" },
  cmd = "KulalaScratchpad",
  after = function()
    require("kulala").setup({
      -- your configuration comes here
      global_keymaps = true,
      global_keymaps_prefix = "<leader>R",
      kulala_keymaps_prefix = "",
      default_env = "staging",
    })

    vim.api.nvim_create_user_command("KulalaScratchpad", function()
      require("kulala").scratchpad()
    end, { desc = "Open Kulala Scratchpad" })
  end,
}
