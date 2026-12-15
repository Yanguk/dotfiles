-- ┌──────┐
-- │ 키맵 │
-- └──────┘
--
-- 버퍼 전용 키맵은 해당 플러그인 설정에 있다 (gitsigns: 40_plugins.lua, LSP: 50_coding.lua)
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

-- 파일 탐색, 심볼
nmap("-",  "<Cmd>Oil<CR>",           "Open parent directory")
nmap("gO", "<Cmd>AerialToggle!<CR>", "Symbols (Aerial)")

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
map({ "n", "t" }, [[<C-\>]], "<Cmd>lua Snacks.terminal()<CR>", { desc = "Toggle terminal" })
map("t", "<C-x>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })
map({ "n", "x", "i", "t" }, "<C-.>", "<Cmd>lua require('sidekick.cli').toggle()<CR>", { desc = "Sidekick toggle" })

-- Leader ======================================================================

-- which-key 에 표시할 그룹 이름 (40_plugins.lua 에서 사용). 그룹을 새로 만들면 여기에 추가
Config.leader_groups = {
  { "<Leader>a", group = "AI",            mode = { "n", "x" } },
  { "<Leader>c", group = "Color" },
  { "<Leader>f", group = "Find / Format", mode = { "n", "x" } },
  { "<Leader>g", group = "Git" },
  { "<Leader>h", group = "Hunk",          mode = { "n", "x" } },
  { "<Leader>j", group = "JJ" },
  { "<Leader>l", group = "List" },
  { "<Leader>m", group = "Marks" },
  { "<Leader>s", group = "Search",        mode = { "n", "x" } },
  { "<Leader>t", group = "Toggle" },
}

-- a: AI (Sidekick)
nmap_leader("aa", "<Cmd>lua require('sidekick.cli').toggle({ name = 'claude', focus = true })<CR>", "Toggle Claude")
nmap_leader("ac", "<Cmd>lua require('sidekick.cli').focus()<CR>",                                   "Focus")
nmap_leader("ad", "<Cmd>lua require('sidekick.cli').close()<CR>",                                   "Detach session")
nmap_leader("af", "<Cmd>lua require('sidekick.cli').send({ msg = '{file}' })<CR>",                  "Send file")
nmap_leader("ap", "<Cmd>lua require('sidekick.cli').prompt()<CR>",                                  "Select prompt")
nmap_leader("as", "<Cmd>lua require('sidekick.cli').select()<CR>",                                  "Select CLI")
nmap_leader("at", "<Cmd>lua require('sidekick.cli').send({ msg = '{this}' })<CR>",                  "Send this")
xmap_leader("ap", "<Cmd>lua require('sidekick.cli').prompt()<CR>",                                  "Select prompt")
xmap_leader("at", "<Cmd>lua require('sidekick.cli').send({ msg = '{this}' })<CR>",                  "Send this")
xmap_leader("av", "<Cmd>lua require('sidekick.cli').send({ msg = '{selection}' })<CR>",             "Send selection")

-- c: Color
nmap_leader("ch", "<Cmd>lua require('oklch-color-picker').highlight.toggle()<CR>",  "Toggle highlight")
nmap_leader("co", "<Cmd>lua require('oklch-color-picker').open_picker()<CR>",       "Open picker")
nmap_leader("cv", "<Cmd>lua require('oklch-color-picker').pick_under_cursor()<CR>", "Pick under cursor")

-- f: Find / Format
nmap_leader("fb", "<Cmd>lua Snacks.picker.buffers()<CR>",                                            "Buffers")
nmap_leader("ff", "<Cmd>lua require('fff').find_files()<CR>",                                        "Files")
nmap_leader("fg", "<Cmd>lua require('fff').live_grep()<CR>",                                         "Grep")
nmap_leader("fz", "<Cmd>lua require('fff').live_grep({ grep = { modes = { 'fuzzy', 'plain' } } })<CR>", "Fuzzy grep")
nmap_leader("fw", "<Cmd>lua require('fff').live_grep_under_cursor()<CR>",                            "Grep current word")
xmap_leader("fw", "<Cmd>lua require('fff').live_grep_under_cursor()<CR>",                            "Grep selection")
nmap_leader("fm", "<Cmd>Format<CR>",                                                                 "Format buffer")
xmap_leader("fm", ":Format<CR>",                                                                     "Format selection")

-- g: Git
nmap_leader("gs", "<Cmd>lua Snacks.picker.git_status()<CR>",   "Status")
nmap_leader("dv", "<Cmd>lua Snacks.picker.git_log_file()<CR>", "Git log (current file)")

-- j: JJ
nmap_leader("jc", "<Cmd>JJUICurrentFile<CR>",       "JJUI (current file)")
nmap_leader("jf", "<Cmd>JJUIFilterCurrentFile<CR>", "Log (current file)")
nmap_leader("jj", "<Cmd>JJUI<CR>",                  "JJUI")
nmap_leader("jl", "<Cmd>JJUIFilter<CR>",            "Log")

-- l: List (Trouble)
nmap_leader("lx", "<Cmd>Trouble diagnostics toggle filter.buf=0<CR>", "Diagnostics (buffer)")
nmap_leader("lX", "<Cmd>Trouble diagnostics toggle<CR>",              "Diagnostics")

-- m: Marks
nmap_leader("md", "<Cmd>delmarks!<CR>",         "Delete marks")
nmap_leader("mD", "<Cmd>delmarks a-zA-Z0-9<CR>", "Delete all marks")

-- s: Search (grug-far)
nmap_leader("S",  "<Cmd>lua require('grug-far').open({ transient = true })<CR>",                                       "Search and replace")
nmap_leader("sp", "<Cmd>lua require('grug-far').open({ prefills = { paths = vim.fn.expand('%') } })<CR>",              "Current file")
nmap_leader("sw", "<Cmd>lua require('grug-far').open({ prefills = { search = vim.fn.expand('<cword>') } })<CR>",       "Current word")
xmap_leader("sw", "<Cmd>lua require('grug-far').with_visual_selection({ prefills = { paths = vim.fn.expand('%') } })<CR>", "Selection")

-- t: Toggle
nmap_leader("tf", "<Cmd>FormatToggle<CR>", "Autoformat")

-- 그 외
nmap_leader("?", "<Cmd>lua require('which-key').show({ global = false })<CR>", "Buffer local keymaps")
nmap_leader("x", "<Cmd>lua Snacks.bufdelete()<CR>",                            "Delete buffer")
nmap_leader("X", "<Cmd>lua Snacks.bufdelete.other()<CR>",                      "Delete other buffers")
nmap_leader("z", "<Cmd>lua Snacks.zen()<CR>",                                  "Zen mode")
nmap_leader("Z", "<Cmd>lua Snacks.zen.zoom()<CR>",                             "Zoom")
-- stylua: ignore end

-- 명령 ========================================================================

vim.api.nvim_create_user_command("Tcc", function()
  require("text-case").cycle()
end, { desc = "Cycle kebab → camel → snake case" })

vim.api.nvim_create_user_command("Pwd", function()
  vim.fn.setreg("+", vim.fn.expand("%:p"))
end, { desc = "Copy file path" })
