-- venn.nvim: ASCII 다이어그램 그리기 (:Venn 으로 hydra 그리기 모드 토글)

local HINT = [[
 Arrow^^^^^^   Select region with <C-v>
 ^ ^ _K_ ^ ^   _f_: surround it with box
 _H_ ^ ^ _L_
 ^ ^ _J_ ^ ^                      _<Esc>_
]]

-- :VBox<CR>는 매번 cmdline 모드를 거쳐 연속 입력 시 렉이 생기므로 venn API를 직접 호출.
-- keys를 normal!로 실행해 '<, '> 마크를 잡은 뒤 그 영역에 박스(폭/높이 1이면 선)를 그림
local function draw(keys)
  return function()
    vim.cmd.normal({ vim.keycode(keys .. "<Esc>"), bang = true })
    require("venn").draw_box("s")
  end
end

-- 그리기 중 렉을 줄이기 위해 잠시 끌 플러그인들.
-- 각 함수는 실제로 껐을 때만 복원 함수를 반환한다 (원래 꺼져 있던 건 건드리지 않음)
local pausers = {
  -- 커서 애니메이션
  function()
    local smear = package.loaded["smear_cursor"]
    if not (smear and smear.enabled) then
      return nil
    end
    smear.enabled = false
    return function()
      smear.enabled = true
    end
  end,

  -- markdown 렌더링 (현재 버퍼만)
  function()
    if not package.loaded["render-markdown"] then
      return nil
    end
    local api = require("render-markdown.api")
    local buf = vim.api.nvim_get_current_buf()
    if not api.get(buf) then
      return nil
    end
    api.buf_disable()
    return function()
      if vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim_buf_call(buf, api.buf_enable)
      end
    end
  end,
}

local resumers = {}

local function pause_plugins()
  resumers = {}
  for _, pause in ipairs(pausers) do
    table.insert(resumers, pause())
  end
end

local function resume_plugins()
  for _, resume in ipairs(resumers) do
    resume()
  end
  resumers = {}
end

vim.pack.add(
  { "https://github.com/nvimtools/hydra.nvim", "https://github.com/jbyuki/venn.nvim" },
  { load = function() end }
)

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "Venn",
  once = true,
  callback = function()
    vim.cmd.packadd("hydra.nvim")
    vim.cmd.packadd("venn.nvim")
    local venn = require("hydra")({
      name = "Draw Diagram",
      hint = HINT,
      mode = "n",
      config = {
        color = "pink",
        hint = { float_opts = { border = "rounded" } },
        -- on_enter에서 vim.o로 바꾼 옵션은 hydra 종료 시 자동 복원됨
        on_enter = function()
          vim.o.virtualedit = "all"
          pause_plugins()
        end,
        -- hydra가 on_enter/on_exit의 환경을 setfenv로 바꾸므로 공유 함수를 직접 넘기지 않음
        on_exit = function()
          resume_plugins()
        end,
      },
      heads = {
        { "H", draw("<C-v>h") },
        { "J", draw("<C-v>j") },
        { "K", draw("<C-v>k") },
        { "L", draw("<C-v>l") },
        -- visual 모드를 빠져나가야 '<, '> 마크가 현재 선택 영역으로 갱신됨
        { "f", draw(""), { mode = "v" } },
        { "<Esc>", nil, { exit = true } },
      },
    })

    vim.api.nvim_create_user_command("Venn", function()
      -- pink hydra는 keymap layer로 동작하므로 layer를 종료해야 옵션/키맵이 복원됨
      if venn.layer.active then
        venn.layer:exit()
      else
        venn:activate()
      end
    end, { desc = "Toggle Draw Diagram (venn)" })
  end,
})
