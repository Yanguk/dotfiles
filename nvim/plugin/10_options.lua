-- ┌──────┐
-- │ 옵션 │
-- └──────┘

vim.env.ZDOTDIR = vim.fn.expand("$HOME/.config/zsh")

local opt = vim.opt
local o = vim.o
local g = vim.g

g.mapleader = " "
g.maplocalleader = "\\"

opt.laststatus = 3
o.showmode = false

o.clipboard = "unnamedplus"
o.cursorline = true
o.cursorlineopt = "number"

-- Indenting
o.expandtab = true
o.shiftwidth = 2
o.smartindent = true
o.tabstop = 2
o.softtabstop = 2

opt.fillchars = {
  eob = " ",
  fold = " ",
  -- foldcolumn 에는 접힌 곳만 표시
  foldopen = " ",
  foldclose = "",
  foldsep = " ",
  foldinner = " ",
}

-- Folding (기본은 indent, treesitter 버퍼는 50_coding.lua 에서 expr 로 전환)
o.foldmethod = "indent"
o.foldtext = "" -- 접힌 첫 줄을 구문 강조 그대로 표시
o.foldcolumn = "1"
o.foldlevel = 99
o.foldlevelstart = 99
o.foldenable = true
o.ignorecase = true
o.smartcase = true
o.mouse = "a"

-- Numbers
o.number = true
o.numberwidth = 2
o.ruler = false

o.termguicolors = true
opt.wrap = false
opt.whichwrap:append("<>[]hl")

-- disable nvim intro
opt.shortmess:append("sI")

o.signcolumn = "yes"
o.splitbelow = true
o.splitright = true
o.splitkeep = "screen" -- 창을 나누거나 닫을 때 본문이 밀리지 않게
o.virtualedit = "block" -- 블록 선택은 줄 끝을 넘어갈 수 있게
o.timeoutlen = 400
o.undofile = true

-- :grep. 기본값의 -uu 를 빼서 .gitignore 를 따르게 한다
o.grepprg = "rg --vimgrep --smart-case"

opt.swapfile = false -- don't create backup files

vim.filetype.add({
  extension = {
    http = "http", -- .http 파일을 http 파일타입으로 설정
  },
  filename = {
    ["nix.conf"] = "nix", -- nix.conf 파일을 nix 파일타입으로 설정
  },
  pattern = {
    -- INFO: Match filenames like - ".env.example", ".env.local" and so on
    ["%.env%.[%w_.-]+"] = "sh",
  },
})

require("bigfile").setup()

Config.new_autocmd("VimResized", "*", function()
  vim.cmd("wincmd =")
end, "Resize panes")

-- o/O 로 줄을 추가할 때 주석 기호를 붙이지 않는다 (ftplugin 이 덮어쓰므로 FileType 마다)
Config.new_autocmd("FileType", "*", function()
  vim.cmd("setlocal formatoptions-=o")
end, "No comment leader on o/O")

-- vim.diagnostic.config({ virtual_text = true })

-- 메시지·cmdline 을 내장 ui2 로 표시 (tiny-cmdline.nvim 이 cmdline 을 플로팅으로 띄움)
o.cmdheight = 0
o.showcmdloc = "statusline" -- 대기 중인 키(d3 등)는 statusline 의 %S 로
require("vim._core.ui2").enable({
  -- 메시지는 우측 하단 msg 창에 잠깐 띄웠다가 'messagesopt' timeout 뒤 사라지게
  msg = { targets = "msg" },
})
