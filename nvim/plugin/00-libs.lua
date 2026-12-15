-- 다른 플러그인이 require 하는 라이브러리 (plugin/ 은 파일명 순으로 실행되므로 00- 으로 먼저 로드)
vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim", -- octo, todo-comments, leetcode
  "https://github.com/MunifTanjim/nui.nvim", -- hunk, leetcode
  "https://github.com/rafamadriz/friendly-snippets", -- blink.cmp 스니펫
})
