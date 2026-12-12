return {
  "lualine.nvim",
  src = "https://github.com/nvim-lualine/lualine.nvim",
  lazy = false,
  before = function()
    -- 모드 표시에 noice 상태를 쓰므로 먼저 로드
    require("lz.n").trigger_load("noice.nvim")
    -- winbar 의 navic 컴포넌트는 setup 시점에 로드되고, 실패하면 다시 시도하지 않으므로 먼저 로드
    require("lz.n").trigger_load("nvim-navic")
  end,
  after = function()
    require("lualine").setup({
      sections = {
        lualine_c = { { "filename", path = 2 } },
        lualine_x = {
          {
            require("noice").api.status.mode.get,
            cond = require("noice").api.status.mode.has,
            color = { fg = "#ff9e64" },
          },
          "encoding",
          "fileformat",
          "filetype",
        },
      },
      winbar = {
        lualine_c = {
          {
            "navic",
          },
        },
      },
    })
  end,
}
