-- 큰 파일은 filetype 을 bigfile 로 바꿔 treesitter·LSP 등이 붙지 않게 한다

local M = {}

local max_size = 1.5 * 1024 * 1024
local max_line_length = 1000 -- 평균 줄 길이 (minify 된 파일)

M.setup = function()
  vim.filetype.add({
    pattern = {
      [".*"] = function(path, buf)
        if not path or not buf or vim.bo[buf].filetype == "bigfile" then
          return
        end
        -- 아래 autocmd 에서 원래 filetype 을 찾을 때는 건너뛴다
        if path ~= vim.fs.normalize(vim.api.nvim_buf_get_name(buf)) then
          return
        end

        local size = vim.fn.getfsize(path)
        if size <= 0 then
          return
        end

        local lines = vim.api.nvim_buf_line_count(buf)
        if size > max_size or (size - lines) / lines > max_line_length then
          return "bigfile"
        end
      end,
    },
  })

  Config.new_autocmd("FileType", "bigfile", function(ev)
    vim.b[ev.buf].completion = false -- blink.cmp
    vim.b[ev.buf].minihipatterns_disable = true

    vim.api.nvim_buf_call(ev.buf, function()
      vim.wo[0][0].foldmethod = "manual"
      vim.wo[0][0].conceallevel = 0
    end)

    -- 구문 강조는 가벼운 내장 syntax 로만
    local ft = vim.filetype.match({ buf = ev.buf }) or ""
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(ev.buf) then
        vim.bo[ev.buf].syntax = ft
      end
    end)

    vim.notify("큰 파일이라 일부 기능을 끔", vim.log.levels.WARN)
  end, "Big file")
end

return M
