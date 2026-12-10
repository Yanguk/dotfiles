vim.loader.enable()

vim.env.LAZYROOT = vim.fn.stdpath("data") .. "/lazy"

-- Bootstrap lazy.nvim
local lazypath = vim.env.LAZYROOT .. "/lazy.nvim"

if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
require("options")

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- import your plugins
    { import = "plugins" },
  },
  -- Configure any other settings here. See the documentation for more details.
  -- colorscheme that will be used when installing plugins.
  install = { colorscheme = { "habamax" } },
  -- automatically check for plugin updates
  -- checker = { enabled = true },
  performance = {
    rtp = {
      -- 0.13 런타임 plugin/ 에 실제로 존재하는 것만 나열
      disabled_plugins = {
        "dir", -- 0.13 기본 디렉터리 브라우저 (oil.nvim 사용)
        "gzip",
        "matchit",
        "netrwPlugin",
        "rplugin",
        "tarPlugin",
        "tutor",
        "zip",
      },
    },
  },
})

vim.schedule(function()
  require("mappings")
end)

-- -- Undercurl Test
-- vim.cmd([[let &t_Cs = "\e[4:3m"]])
-- vim.cmd([[let &t_Ce = "\e[4:0m"]])
-- vim.opt.spell = true
-- vim.opt.spelllang = { "en_us" }
