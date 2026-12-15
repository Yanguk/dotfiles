-- 실패해도 다른 플러그인 설치·업데이트가 중단되지 않도록 에러는 알리기만 한다
local function build()
  local ok, err = pcall(require("fff.download").download_or_build_binary)

  if not ok then
    vim.notify("fff.nvim build 실패\n" .. err, vim.log.levels.ERROR)
  end
end

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "fff.nvim" and ev.data.kind == "update" then
      build()
    end
  end,
})

vim.pack.add({ "https://github.com/dmtrKovalenko/fff.nvim" })

-- 첫 설치: lockfile 설치는 첫 vim.pack.add 에서 한꺼번에 끝나 위 autocmd 가 놓치므로 결과물 유무로 판단
if not vim.uv.fs_stat(require("fff.download").get_binary_path()) then
  build()
end

require("fff").setup({
  layout = {
    prompt_position = "top",
  },
})

vim.keymap.set("n", "<leader>ff", function()
  require("fff").find_files()
end, { desc = "FFFind files" })
vim.keymap.set("n", "<leader>fg", function()
  require("fff").live_grep()
end, { desc = "LiFFFe grep" })
vim.keymap.set("n", "<leader>fz", function()
  require("fff").live_grep({ grep = { modes = { "fuzzy", "plain" } } })
end, { desc = "Live fffuzy grep" })
vim.keymap.set({ "n", "x" }, "<leader>fw", function()
  require("fff").live_grep_under_cursor()
end, { desc = "Search current word / selection" })
