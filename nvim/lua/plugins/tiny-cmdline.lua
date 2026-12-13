return {
  "tiny-cmdline.nvim",
  src = "https://github.com/rachartier/tiny-cmdline.nvim",
  -- UIEnter 에 스스로 초기화하므로 시작 시 로드 (ui2·cmdheight 는 options.lua)
  lazy = false,
  after = function()
    require("tiny-cmdline").setup({
      on_reposition = require("tiny-cmdline").adapters.blink, -- blink.cmp 메뉴를 플로팅 cmdline 에 맞춤
    })
  end,
}
