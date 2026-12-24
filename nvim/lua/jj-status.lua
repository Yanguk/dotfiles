-- statusline 에 현재 jj change 를 보여준다 (예: "wnns feat(jj): hunk…", "styn (empty)")
-- jj 의 prompt 템플릿(~/.config/jj/config.toml)을 그대로 써서 p10k 프롬프트와 모양을 맞춘다

local M = {}

local template = [[separate(" ", prompt, truncate_end(30, description.first_line(), "…"))]]

local text = ""
local running, pending = false, false

local refresh
refresh = function()
  if running then
    pending = true
    return
  end
  running = true

  -- 스냅샷을 찍어야 저장한 변경이 (empty) 여부에 반영된다
  local cmd = { "jj", "log", "-r", "@", "--no-graph", "--color=never", "-T", template }
  vim.system(cmd, { text = true, cwd = vim.fn.getcwd() }, function(res)
    vim.schedule(function()
      local new = res.code == 0 and vim.trim(res.stdout) or ""
      if new ~= text then
        text = new
        vim.cmd.redrawstatus()
      end
      running = false
      if pending then
        pending = false
        refresh()
      end
    end)
  end)
end

M.get = function()
  return text
end

M.setup = function()
  -- 터미널에서 jj 를 쓰고 돌아올 때(TermLeave·FocusGained), 저장·디렉터리 이동 후 갱신
  local events = { "VimEnter", "DirChanged", "BufWritePost", "FocusGained", "TermLeave", "ShellCmdPost" }
  for _, event in ipairs(events) do
    Config.new_autocmd(event, "*", refresh, "Refresh jj status")
  end
end

return M
