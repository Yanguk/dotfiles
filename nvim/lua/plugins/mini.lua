local function noice_mode()
  local noice = package.loaded.noice -- DeferredUIEnter 에 로드되므로 그 전엔 비워 둔다

  return noice and noice.api.status.mode.has() and noice.api.status.mode.get() or ""
end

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
  {
    "mini.statusline",
    src = "https://github.com/nvim-mini/mini.statusline",
    version = vim.version.range("*"),
    lazy = false,
    after = function()
      local statusline = require("mini.statusline")

      vim.api.nvim_set_hl(0, "MiniStatuslineNoiceMode", { fg = "#ff9e64", default = true })

      statusline.setup({
        content = {
          active = function()
            local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })

            return statusline.combine_groups({
              { hl = mode_hl, strings = { mode } },
              {
                hl = "MiniStatuslineDevinfo",
                strings = {
                  statusline.section_git({ trunc_width = 40 }),
                  statusline.section_diff({ trunc_width = 75 }),
                  statusline.section_diagnostics({ trunc_width = 75 }),
                  statusline.section_lsp({ trunc_width = 75 }),
                },
              },
              "%<",
              { hl = "MiniStatuslineFilename", strings = { statusline.section_filename({ trunc_width = 140 }) } },
              "%=",
              { hl = "MiniStatuslineNoiceMode", strings = { noice_mode() } },
              { hl = "MiniStatuslineFileinfo", strings = { statusline.section_fileinfo({ trunc_width = 120 }) } },
              {
                hl = mode_hl,
                strings = {
                  statusline.section_searchcount({ trunc_width = 75 }),
                  statusline.section_location({ trunc_width = 75 }),
                },
              },
            })
          end,
        },
      })
    end,
  },
  {
    "mini.tabline",
    src = "https://github.com/nvim-mini/mini.tabline",
    version = vim.version.range("*"),
    lazy = false,
    after = function()
      require("mini.tabline").setup()

      local map = vim.keymap.set

      map("n", "<Tab>", "<Cmd>bnext<CR>", { desc = "Move to next buffer" })
      map("n", "<S-Tab>", "<Cmd>bprevious<CR>", { desc = "Move to previous buffer" })

      -- mini.tabline 은 listed 버퍼를 번호 순으로 보여주므로 같은 순서로 이동
      for i = 1, 9 do
        map("n", string.format("<A-%d>", i), function()
          local buf = vim.fn.getbufinfo({ buflisted = 1 })[i]

          if buf then
            vim.api.nvim_set_current_buf(buf.bufnr)
          end
        end, { silent = true, desc = string.format("Go to buffer %d", i) })
      end
    end,
  },
}
