-- ┌────────┐
-- │ mini.* │
-- └────────┘

local now, later = Config.now, Config.later

now(function()
  require("mini.icons").setup()
  MiniIcons.mock_nvim_web_devicons() -- nvim-web-devicons 만 지원하는 플러그인용 (leetcode 등)
end)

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

-- 누른 키 다음에 올 수 있는 키맵 안내
later(function()
  local clue = require("mini.clue")

  clue.setup({
    window = { delay = 300, config = { width = 45 } },
    clues = {
      Config.leader_groups,
      clue.gen_clues.g(),
      clue.gen_clues.marks(),
      clue.gen_clues.registers(),
      clue.gen_clues.square_brackets(),
      clue.gen_clues.windows(),
      clue.gen_clues.z(),
    },
    triggers = {
      { mode = { "n", "x" }, keys = "<Leader>" },
      { mode = { "n", "x" }, keys = "g" },
      { mode = { "n", "x" }, keys = "z" },
      { mode = { "n", "x" }, keys = "[" },
      { mode = { "n", "x" }, keys = "]" },
      { mode = { "n", "x" }, keys = "'" },
      { mode = { "n", "x" }, keys = "`" },
      { mode = { "n", "x" }, keys = '"' },
      { mode = { "i", "c" }, keys = "<C-r>" },
      { mode = "n", keys = "<C-w>" },
    },
  })

  -- clue 가 매크로용으로 덮어쓰는 Q 를 내장 멀티커서로 되돌린다
  vim.keymap.del("n", "Q")
end)

-- TODO, FIXME 등 강조
later(function()
  local function word(list, group)
    return {
      pattern = vim.tbl_map(function(w)
        return "%f[%w]()" .. w .. "():"
      end, list),
      group = group,
    }
  end

  require("mini.hipatterns").setup({
    highlighters = {
      fixme = word({ "FIXME", "FIX", "BUG" }, "MiniHipatternsFixme"),
      hack = word({ "HACK", "WARN", "WARNING" }, "MiniHipatternsHack"),
      todo = word({ "TODO" }, "MiniHipatternsTodo"),
      note = word({ "NOTE", "INFO", "PERF", "TEST" }, "MiniHipatternsNote"),
    },
  })
end)

-- 괄호·따옴표 자동 닫기 (markdown 은 after/ftplugin/markdown.lua 에서 끔)
later(function()
  require("mini.pairs").setup()
end)

-- vim-surround 방식 키 (:h MiniSurround-vim-surround-config). s 는 leap 이 쓴다
later(function()
  require("mini.surround").setup({
    mappings = {
      add = "ys",
      delete = "ds",
      find = "",
      find_left = "",
      highlight = "",
      replace = "cs",
      suffix_last = "",
      suffix_next = "",
    },
    search_method = "cover_or_next",
  })

  -- 비주얼 모드는 S, 줄 전체는 yss
  vim.keymap.del("x", "ys")
  vim.keymap.set("x", "S", [[:<C-u>lua MiniSurround.add('visual')<CR>]], { silent = true, desc = "Add surrounding" })
  vim.keymap.set("n", "yss", "ys_", { remap = true, desc = "Add surrounding to line" })
end)

-- <M-h/j/k/l> 로 현재 줄이나 선택 영역 옮기기
later(function()
  require("mini.move").setup()
end)
