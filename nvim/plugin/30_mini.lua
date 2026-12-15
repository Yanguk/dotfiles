-- ┌────────┐
-- │ mini.* │
-- └────────┘

local now, later = Config.now, Config.later

vim.pack.add({
  { src = "https://github.com/nvim-mini/mini.statusline", version = vim.version.range("*") },
  { src = "https://github.com/nvim-mini/mini.tabline", version = vim.version.range("*") },
  "https://github.com/nvim-mini/mini.trailspace",
})

now(function()
  -- cmdheight=0 이라 매크로 녹화 표시가 보이지 않으므로 statusline 에 띄운다
  local function recording()
    local reg = vim.fn.reg_recording()

    return reg ~= "" and "recording @" .. reg or ""
  end

  local statusline = require("mini.statusline")

  statusline.setup({
    content = {
      active = function()
        local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })

        return statusline.combine_groups({
          { hl = mode_hl, strings = { mode } },
          {
            hl = "MiniStatuslineDevinfo",
            strings = {
              statusline.section_diff({ trunc_width = 75 }),
              statusline.section_diagnostics({ trunc_width = 75 }),
              statusline.section_lsp({ trunc_width = 75 }),
            },
          },
          "%<",
          { hl = "MiniStatuslineFilename", strings = { statusline.section_filename({ trunc_width = 140 }) } },
          "%=",
          { hl = "MiniStatuslineRecording", strings = { recording() } },
          { hl = "MiniStatuslineFileinfo", strings = { "%S" } }, -- showcmd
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
end)

now(function()
  require("mini.tabline").setup()
end)

later(function()
  require("mini.trailspace").setup()
end)
