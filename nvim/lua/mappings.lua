-- cSpell:disable
local map = vim.keymap.set
local cmd = vim.api.nvim_create_user_command

map("n", "<Esc>", "<cmd>noh<CR>", { desc = "general clear highlights" })
map("n", "<C-s>", "<cmd>w<CR>", { desc = "file save" })
map("n", ";", ":", { desc = "CMD enter command mode" })
map("v", ";", ":", { desc = "CMD enter command mode" })

-- Trailing Space
-- map(
--   "n",
--   "<leader>ts",
--   (function()
--     local isHighlightEnabled = false
--
--     return function()
--       if isHighlightEnabled then
--         vim.cmd("highlight clear ExtraWhitespace")
--         vim.cmd("match none")
--       else
--         vim.cmd("highlight ExtraWhitespace ctermbg=red guibg=red")
--         vim.cmd("match ExtraWhitespace /\\s\\+$/")
--       end
--
--       isHighlightEnabled = not isHighlightEnabled
--     end
--   end)(),
--   { desc = "[T]oggle trailing [S]pace" }
-- )

-- resize window
map("n", "<A-=>", ":vertical resize +5<CR>", { silent = true }) -- make the window bigger  vertically
map("n", "<A-->", ":vertical resize -5<CR>", { silent = true }) -- make the window smaller vertically
map("n", "<A-+>", ":resize +2<CR>", { silent = true }) -- make the window bigger horizontally by pressing shift and =
map("n", "<A-_>", ":resize -2<CR>", { silent = true }) -- make the window smaller horizontally by pressing shift and -
-- map("n", "<S-A-Up>", ":resize +2<CR>", { silent = true })
-- map("n", "<S-A-Down>", ":resize -2<CR>", { silent = true })
-- map("n", "<S-A-Right>", ":vertical resize +5<CR>", { silent = true })
-- map("n", "<S-A-Left>", ":vertical resize -5<CR>", { silent = true })

-- emoji
map("n", "<leader>eit", function()
  vim.api.nvim_put({ "👍" }, "c", true, true)
end, { desc = "Insert Thumbs Up Emoji" })

map("n", "<leader>eir", function()
  vim.api.nvim_put({ "🚀" }, "c", true, true)
end, { desc = "Insert Rocket Emoji" })

map("n", "<leader>eic", function()
  vim.api.nvim_put({ "💥" }, "c", true, true)
end, { desc = "Insert Explosion Emoji" })

map("n", "<C-h>", "<C-w>h", { desc = "switch window left" })

-- 기본 멀티커서(Q, zq)가 있으면 커서 해제(:h mcursor-clear), 없으면 오른쪽 창 이동
local mcursor_ns = vim.api.nvim_create_namespace("nvim.multicursor")
map("n", "<C-l>", function()
  local has_cursors = #vim.api.nvim_buf_get_extmarks(0, mcursor_ns, 0, -1, { limit = 1 }) > 0

  if has_cursors then
    vim.api.nvim_buf_clear_namespace(0, mcursor_ns, 0, -1)
  else
    vim.cmd.wincmd("l")
  end
end, { desc = "clear multicursors or switch window right" })

map("n", "<C-j>", "<C-w>j", { desc = "switch window down" })
map("n", "<C-k>", "<C-w>k", { desc = "switch window up" })

-- Delete all marks
map("n", "<leader>mD", "<cmd>delmarks a-zA-Z0-9<CR>", { desc = "Delete all marks" })
map("n", "<leader>md", "<cmd>delmarks!<CR>", { desc = "Delete marks" })

cmd("Tcc", require("utils.text-case-convert").cycle_case_style, { desc = "Cycle kebab → camel → snake case" })

cmd("Pwd", function()
  vim.fn.setreg("+", vim.fn.expand("%:p"))
end, { desc = "Copy file path" })
