vim.loader.enable()

-- 사용하지 않는 기본 런타임 플러그인 비활성화
vim.g.loaded_nvim_dir_plugin = 1 -- 0.13 기본 디렉터리 브라우저 (oil.nvim 사용)
vim.g.loaded_gzip = 1
vim.g.loaded_matchit = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_remote_plugins = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_nvim_zip_plugin = 1

-- mapleader 등 옵션은 플러그인보다 먼저 설정
require("options")

-- 플러그인은 plugin/*.lua 에 있고, init.lua 가 끝난 뒤 Neovim 이 파일명 순으로 자동 실행한다 (:h load-plugins)

vim.schedule(function()
  require("mappings")
end)

-- -- Undercurl Test
-- vim.cmd([[let &t_Cs = "\e[4:3m"]])
-- vim.cmd([[let &t_Ce = "\e[4:0m"]])
-- vim.opt.spell = true
-- vim.opt.spelllang = { "en_us" }
