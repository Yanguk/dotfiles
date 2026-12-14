-- rest.nvim: .http 파일 요청 실행 (:Rest run)
-- multipart/form-data 본문은 아직 지원하지 않는다. 미리 만든 본문 파일을 `< ./body` 로 보낸다.

local data = vim.fn.stdpath("data") .. "/site/pack/core/opt/"

-- xml2lua·mimetypes 는 luarocks 전용 배치(lua/ 없이 루트에 모듈)라 rtp 로는 못 찾는다
local function add_root_modules(name)
  local dir = data .. name
  if not package.path:find(dir, 1, true) then
    package.path = dir .. "/?.lua;" .. dir .. "/?/init.lua;" .. package.path
  end
end

return {
  -- rest.nvim 이 rockspec 으로 받는 의존성 (vim.pack 엔 luarocks 가 없어 직접 설치)
  { "nvim-nio", src = "https://github.com/nvim-neotest/nvim-nio", lazy = true },
  { "fidget.nvim", src = "https://github.com/j-hui/fidget.nvim", lazy = true },
  { "xml2lua", src = "https://github.com/manoelcampos/xml2lua", lazy = true },
  { "lua-mimetypes", src = "https://github.com/lunarmodules/lua-mimetypes", lazy = true },
  {
    "rest.nvim",
    src = "https://github.com/rest-nvim/rest.nvim",
    ft = "http",
    cmd = "Rest",
    keys = {
      { "<leader>Rs", "<cmd>Rest run<cr>", desc = "Rest: 커서 위치 요청 실행" },
      { "<leader>Ra", "<cmd>Rest last<cr>", desc = "Rest: 마지막 요청 다시 실행" },
      { "<leader>Ro", "<cmd>Rest open<cr>", desc = "Rest: 결과 창 열기" },
      { "<leader>Re", "<cmd>Rest env select<cr>", desc = "Rest: .env 파일 선택" },
    },
    before = function()
      -- plugin/rest-nvim.lua 가 로드 시점에 의존성을 require 로 확인하므로 먼저 올려 둔다
      add_root_modules("xml2lua")
      add_root_modules("lua-mimetypes")
      require("lz.n").trigger_load({ "nvim-nio", "fidget.nvim" })

      ---@type rest.Opts
      vim.g.rest_nvim = {}
    end,
  },
}
