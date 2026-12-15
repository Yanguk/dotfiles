-- ASCII 다이어그램 그리기 모드 (venn.nvim). 이 파일을 처음 require 할 때 플러그인도 로드된다
vim.cmd.packadd("venn.nvim")

local M = {}

local HINT = " 그리기  HJKL 선(3L 처럼 횟수 가능)  <C-v> 선택 후 f 박스  Esc 종료"

local stop = {} -- 버퍼 → 종료 함수 (그리기 모드일 때만 있음)

-- :VBox 는 매번 cmdline 모드를 거쳐 연속 입력 시 렉이 생기므로 API 를 직접 호출한다
-- venn 은 '<, '> 영역에 그리므로 Esc 로 visual 모드를 빠져나와 마크를 갱신한 뒤 부른다
local function draw(keys)
  vim.cmd.normal({ vim.keycode(keys .. "<Esc>"), bang = true })
  require("venn").draw_box("s")
end

local function start(buf)
  local win = vim.api.nvim_get_current_win()
  local wo = vim.wo[win][0]
  local saved = { virtualedit = wo.virtualedit, winbar = wo.winbar }
  wo.virtualedit = "all"
  wo.winbar = HINT

  -- 그리는 동안 markdown 렌더링을 끈다
  local markdown = package.loaded["render-markdown"] and require("render-markdown.api")
  markdown = markdown and markdown.get(buf) and markdown
  if markdown then
    markdown.buf_disable()
  end

  local restore_maps = {}
  local function map(mode, lhs, rhs)
    local old = vim.fn.maparg(lhs, mode, false, true)
    vim.keymap.set(mode, lhs, rhs, { buf = buf, nowait = true, desc = "Venn" })

    table.insert(restore_maps, function()
      vim.keymap.del(mode, lhs, { buf = buf })
      if old.buffer == 1 then
        vim.fn.mapset(mode, false, old)
      end
    end)
  end

  for lhs, motion in pairs({ H = "h", J = "j", K = "k", L = "l" }) do
    map("n", lhs, function()
      draw("<C-v>" .. vim.v.count1 .. motion)
    end)
  end
  map("x", "f", function()
    draw("")
  end)
  map("n", "<Esc>", M.toggle)

  stop[buf] = function()
    for _, restore in ipairs(restore_maps) do
      restore()
    end
    -- 그리는 사이 창이 닫혔거나 다른 버퍼로 바뀌었으면 되돌릴 게 없다
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
      wo.virtualedit = saved.virtualedit
      wo.winbar = saved.winbar
    end
    if markdown then
      markdown.buf_enable()
    end
  end
end

function M.toggle()
  local buf = vim.api.nvim_get_current_buf()

  if stop[buf] then
    stop[buf]()
    stop[buf] = nil
  else
    start(buf)
  end
end

return M
