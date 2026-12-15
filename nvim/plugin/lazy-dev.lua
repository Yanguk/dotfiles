vim.pack.add({ "https://github.com/folke/lazydev.nvim" }, { load = function() end })

local group = vim.api.nvim_create_augroup("user_lazydev_load", { clear = true })

local function load()
  vim.api.nvim_clear_autocmds({ group = group }) -- 한 번만 로드
  vim.cmd.packadd("lazydev.nvim")

  require("lazydev").setup({
    library = {
      -- See the configuration section for more details
      -- Load luvit types when the `vim.uv` word is found
      { path = "${3rd}/luv/library", words = { "vim%.uv" } },
    },
  })
end

vim.api.nvim_create_autocmd("FileType", { group = group, pattern = "lua", callback = load })
vim.api.nvim_create_autocmd("CmdUndefined", { group = group, pattern = "LazyDev", callback = load })
