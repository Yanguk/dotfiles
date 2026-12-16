-- 하단 터미널 토글. 창을 닫아도 셸은 유지된다

local M = {}

local buf

M.toggle = function()
  local valid = buf ~= nil and vim.api.nvim_buf_is_valid(buf)

  -- 현재 탭에 열려 있으면 닫는다
  if valid then
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.api.nvim_win_get_buf(win) == buf then
        if #vim.api.nvim_tabpage_list_wins(0) == 1 then
          vim.cmd("leftabove new") -- 마지막 창은 닫을 수 없으므로 빈 창을 남긴다
        end
        vim.api.nvim_win_close(win, true)
        return
      end
    end
  end

  if not valid then
    buf = vim.api.nvim_create_buf(false, true)
  end

  vim.cmd("botright split")
  vim.api.nvim_win_set_buf(0, buf)
  vim.api.nvim_win_set_height(0, math.floor(vim.o.lines * 0.4))
  vim.wo[0][0].number = false
  vim.wo[0][0].signcolumn = "no"
  vim.wo[0][0].foldcolumn = "0"
  vim.wo[0][0].winfixheight = true

  if not valid then
    local term_buf = buf

    vim.fn.jobstart(vim.o.shell, {
      term = true,
      on_exit = function()
        if vim.api.nvim_buf_is_valid(term_buf) then
          vim.api.nvim_buf_delete(term_buf, { force = true })
        end
      end,
    })
  end

  vim.cmd.startinsert()
end

return M
