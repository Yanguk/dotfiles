return {
  {
    "mini.icons",
    src = "https://github.com/nvim-mini/mini.icons",
    version = vim.version.range("*"),
    lazy = false,
    -- 다른 eager 플러그인(snacks 등)보다 먼저
    priority = 1050,
    beforeAll = function()
      -- nvim-web-devicons 를 요구하는 플러그인에는 mini.icons 로 흉내낸 모듈을 제공
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
    after = function()
      require("mini.icons").setup({
        extension = {},
      })
    end,
  },
  {
    "mini.trailspace",
    src = "https://github.com/nvim-mini/mini.trailspace",
    event = "BufReadPost",
    after = function()
      require("mini.trailspace").setup({})
    end,
  },
}
