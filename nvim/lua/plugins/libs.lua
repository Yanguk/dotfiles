-- 다른 플러그인이 require 하는 라이브러리: 시작할 때 rtp 에 올려둔다
return {
  { "plenary.nvim", src = "https://github.com/nvim-lua/plenary.nvim", lazy = false }, -- octo, todo-comments, leetcode
  { "nui.nvim", src = "https://github.com/MunifTanjim/nui.nvim", lazy = false }, -- noice, hunk, leetcode
  { "friendly-snippets", src = "https://github.com/rafamadriz/friendly-snippets", lazy = false }, -- blink.cmp 스니펫
  { "hydra.nvim", src = "https://github.com/nvimtools/hydra.nvim", lazy = true }, -- venn 이 trigger_load
}
