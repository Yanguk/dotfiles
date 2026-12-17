-- ┌──────┐
-- │ 키맵 │
-- └──────┘
--
-- 버퍼 전용 키맵은 해당 플러그인 설정에 있다 (LSP: 50_coding.lua)
-- <Cmd>...<CR> 는 누를 때 실행되므로 플러그인이 나중에 로드돼도 된다

-- cSpell:disable
-- stylua: ignore start
local map = vim.keymap.set

local nmap = function(lhs, rhs, desc) map("n", lhs, rhs, { desc = desc }) end
local nmap_leader = function(suffix, rhs, desc) map("n", "<Leader>" .. suffix, rhs, { desc = desc }) end
local xmap_leader = function(suffix, rhs, desc) map("x", "<Leader>" .. suffix, rhs, { desc = desc }) end

-- 일반 ========================================================================

nmap("<Esc>", "<Cmd>noh<CR>", "Clear highlights")
nmap("<C-s>", "<Cmd>w<CR>",   "Save file")
map({ "n", "x" }, ";", ":", { desc = "Command mode" })

-- 창 이동
nmap("<C-h>", "<C-w>h", "Window left")
nmap("<C-j>", "<C-w>j", "Window down")
nmap("<C-k>", "<C-w>k", "Window up")

-- 기본 멀티커서(Q, zq)가 있으면 커서 해제(:h mcursor-clear), 없으면 오른쪽 창 이동
local mcursor_ns = vim.api.nvim_create_namespace("nvim.multicursor")

nmap("<C-l>", function()
  local has_cursors = #vim.api.nvim_buf_get_extmarks(0, mcursor_ns, 0, -1, { limit = 1 }) > 0

  if has_cursors then
    vim.api.nvim_buf_clear_namespace(0, mcursor_ns, 0, -1)
  else
    vim.cmd.wincmd("l")
  end
end, "Clear multicursors or window right")

-- 창 크기
nmap("<A-=>", "<Cmd>vertical resize +5<CR>", "Wider")
nmap("<A-->", "<Cmd>vertical resize -5<CR>", "Narrower")
nmap("<A-+>", "<Cmd>resize +2<CR>",          "Taller")
nmap("<A-_>", "<Cmd>resize -2<CR>",          "Shorter")

-- 버퍼
nmap("<Tab>",   "<Cmd>bnext<CR>",     "Next buffer")
nmap("<S-Tab>", "<Cmd>bprevious<CR>", "Previous buffer")

-- mini.tabline 은 listed 버퍼를 번호 순으로 보여주므로 같은 순서로 이동
for i = 1, 9 do
  nmap(("<A-%d>"):format(i), function()
    local buf = vim.fn.getbufinfo({ buflisted = 1 })[i]

    if buf then
      vim.api.nvim_set_current_buf(buf.bufnr)
    end
  end, ("Go to buffer %d"):format(i))
end

-- 심볼
nmap("gO", "<Cmd>Pick lsp scope='document_symbol'<CR>", "Symbols")

-- LSP (Trouble)
nmap("gd",  "<Cmd>Trouble lsp_definitions toggle focus=true auto_refresh=false<CR>",     "Definitions")
nmap("grr", "<Cmd>Trouble lsp_references toggle focus=true auto_refresh=false<CR>",      "References")
nmap("gri", "<Cmd>Trouble lsp_implementations toggle focus=true auto_refresh=false<CR>", "Implementations")
nmap("grt", "<Cmd>Trouble lsp_type_definition toggle focus=true auto_refresh=false<CR>", "Type definitions")

-- leap
map({ "n", "x", "o" }, "s", "<Plug>(leap)", { desc = "Leap" })
nmap("S", "<Plug>(leap-from-window)", "Leap from window")
-- 원격 동작: 다른 위치로 가서 operator 를 수행하고 돌아온다
map("o", "r", "<Plug>(leap-visit)", { desc = "Leap visit" })
map({ "x", "o" }, "R", function()
  require("leap.treesitter").select({
    opts = require("leap.user").with_traversal_keys("R", "r"),
  })
end, { desc = "Leap treesitter select" })

-- debugprint (g?p, g?v 등은 플러그인 기본 키맵)
nmap("g?d", "<Cmd>DeleteDebugPrints<CR>", "Delete debug prints")

-- 터미널
map({ "n", "t" }, [[<C-\>]], "<Cmd>lua require('terminal').toggle()<CR>", { desc = "Toggle terminal" })
map("t", "<C-x>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- Leader ======================================================================

-- mini.clue 에 표시할 그룹 이름 (30_mini.lua 에서 사용). 그룹을 새로 만들면 여기에 추가
Config.leader_groups = {
  { mode = "n"         , keys = "<Leader>b", desc = "+Buffer" },
  { mode = "n"         , keys = "<Leader>c", desc = "+Color" },
  { mode = "n"         , keys = "<Leader>e", desc = "+Explore" },
  { mode = { "n", "x" }, keys = "<Leader>f", desc = "+Find / Format" },
  { mode = "n"         , keys = "<Leader>g", desc = "+Git" },
  { mode = "n"         , keys = "<Leader>j", desc = "+JJ" },
  { mode = "n"         , keys = "<Leader>m", desc = "+Marks" },
  { mode = "n"         , keys = "<Leader>t", desc = "+Toggle" },
  { mode = "n"         , keys = "<Leader>x", desc = "+Diagnostics" },
}

-- b: Buffer (창 배치는 유지)
nmap_leader("bd", "<Cmd>lua MiniBufremove.delete()<CR>", "Delete buffer")
nmap_leader("bo", function()
  local current = vim.api.nvim_get_current_buf()

  for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    if buf.bufnr ~= current then
      MiniBufremove.delete(buf.bufnr)
    end
  end
  vim.cmd.redrawtabline() -- 안 보이던 버퍼를 지우면 탭라인이 바로 갱신되지 않는다
end, "Delete other buffers")

-- c: Color
nmap_leader("ch", "<Cmd>lua require('oklch-color-picker').highlight.toggle()<CR>",  "Toggle highlight")
nmap_leader("co", "<Cmd>lua require('oklch-color-picker').open_picker()<CR>",       "Open picker")
nmap_leader("cv", "<Cmd>lua require('oklch-color-picker').pick_under_cursor()<CR>", "Pick under cursor")

-- e: Explore
nmap_leader("ed", "<Cmd>lua MiniFiles.open()<CR>", "Directory")
nmap_leader("ef", "<Cmd>lua MiniFiles.open(vim.api.nvim_buf_get_name(0))<CR>",                 "File directory")

-- f: Find / Format
nmap_leader("fb", "<Cmd>Pick buffers<CR>",                                                           "Buffers")
nmap_leader("ff", "<Cmd>lua require('fff').find_files()<CR>",                                        "Files")
nmap_leader("fg", "<Cmd>lua require('fff').live_grep()<CR>",                                         "Grep")
nmap_leader("fz", "<Cmd>lua require('fff').live_grep({ grep = { modes = { 'fuzzy', 'plain' } } })<CR>", "Fuzzy grep")
nmap_leader("fw", "<Cmd>lua require('fff').live_grep_under_cursor()<CR>",                            "Grep current word")
xmap_leader("fw", "<Cmd>lua require('fff').live_grep_under_cursor()<CR>",                            "Grep selection")
nmap_leader("fm", "<Cmd>Format<CR>",                                                                 "Format buffer")
xmap_leader("fm", ":Format<CR>",                                                                     "Format selection")

-- g: Git
nmap_leader("gs", "<Cmd>Pick git_hunks<CR>",                 "Hunks")
nmap_leader("gl", "<Cmd>Pick git_commits path='%'<CR>",      "Git log (current file)")
nmap_leader("go", "<Cmd>lua MiniDiff.toggle_overlay()<CR>", "Toggle overlay")
-- 현재 줄을 만든 change (jj file annotate). 저장 안 한 변경은 반영되지 않는다
nmap_leader("gb", function()
  local line = vim.fn.line(".")
  local template = [[commit.change_id().shortest(8) ++ " " ++ commit.author().name() ++ " · "]]
    .. [[ ++ commit.author().timestamp().ago() ++ " · " ++ commit.description().first_line() ++ "\n"]]

  vim.system(
    { "jj", "file", "annotate", "-T", template, vim.fn.expand("%:t") },
    { cwd = vim.fn.expand("%:p:h"), text = true },
    vim.schedule_wrap(function(res)
      if res.code ~= 0 then
        return vim.notify(vim.trim(res.stderr), vim.log.levels.WARN)
      end
      vim.notify(vim.split(res.stdout, "\n")[line] or "", vim.log.levels.INFO)
    end)
  )
end, "Annotate line")

-- j: JJ
nmap_leader("jc", "<Cmd>JJUICurrentFile<CR>",       "JJUI (current file)")
nmap_leader("jf", "<Cmd>JJUIFilterCurrentFile<CR>", "Log (current file)")
nmap_leader("jj", "<Cmd>JJUI<CR>",                  "JJUI")
nmap_leader("jl", "<Cmd>JJUIFilter<CR>",            "Log")

-- m: Marks
nmap_leader("md", "<Cmd>delmarks!<CR>",         "Delete marks")
nmap_leader("mD", "<Cmd>delmarks a-zA-Z0-9<CR>", "Delete all marks")

-- t: Toggle
nmap_leader("tf", "<Cmd>FormatToggle<CR>", "Autoformat")
nmap_leader("tv", "<Cmd>Venn<CR>",         "Diagram drawing")

-- x: Diagnostics (Trouble)
nmap_leader("xx", "<Cmd>Trouble diagnostics toggle<CR>",              "Diagnostics")
nmap_leader("xX", "<Cmd>Trouble diagnostics toggle filter.buf=0<CR>", "Diagnostics (buffer)")

-- 그 외
nmap_leader("q", "<Cmd>lua require('quicker').toggle()<CR>", "Toggle quickfix")
nmap_leader("l", "<Cmd>lua require('quicker').toggle({ loclist = true })<CR>", "Toggle loclist")
nmap_leader("?", "<Cmd>Pick keymaps scope='buf'<CR>",      "Buffer local keymaps")
nmap_leader("z", "<Cmd>lua require('mini.misc').zoom()<CR>", "Zoom")
nmap_leader("Z", "<Cmd>lua require('mini.misc').zoom()<CR>", "Zoom")
-- stylua: ignore end

-- 명령 ========================================================================

vim.api.nvim_create_user_command("Tcc", function()
  require("text-case").cycle()
end, { desc = "Cycle kebab → camel → snake case" })

vim.api.nvim_create_user_command("Pwd", function()
  vim.fn.setreg("+", vim.fn.expand("%:p"))
end, { desc = "Copy file path" })
