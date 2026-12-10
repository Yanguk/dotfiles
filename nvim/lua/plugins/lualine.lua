return {
  "nvim-lualine/lualine.nvim",
  config = function()
    require("lualine").setup({
      sections = {
        lualine_c = { { "filename", path = 2 } },
        lualine_x = {
          {
            -- 매크로 녹화 표시 (showmode 꺼져 있고 cmdheight=0 이라 별도 표시)
            function()
              return "recording @" .. vim.fn.reg_recording()
            end,
            cond = function()
              return vim.fn.reg_recording() ~= ""
            end,
            color = { fg = "#ff9e64" },
          },
          -- {
          --   function()
          --     return " "
          --   end,
          --   color = function()
          --     local status = require("sidekick.status").get()
          --
          --     if status then
          --       return status.kind == "Error" and "DiagnosticError" or status.busy and "DiagnosticWarn" or "Special"
          --     end
          --   end,
          --   cond = function()
          --     local status = require("sidekick.status")
          --     return status.get() ~= nil
          --   end,
          -- },
          "encoding",
          "fileformat",
          "filetype",
        },
      },
      winbar = {
        lualine_c = {
          {
            "navic",
          },
        },
      },
    })

    -- 매크로 녹화 시작/종료 즉시 반영 (RecordingLeave 시점엔 reg_recording() 이 아직 남아 있어 schedule)
    vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
      group = vim.api.nvim_create_augroup("user_lualine_recording", { clear = true }),
      callback = function()
        vim.schedule(function()
          require("lualine").refresh()
        end)
      end,
    })
  end,
}
