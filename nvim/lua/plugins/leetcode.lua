local leetcode_config = require("configs.leetcode")

return {
  "leetcode.nvim",
  src = "https://github.com/kawre/leetcode.nvim",
  build = function()
    vim.cmd.packadd("nvim-treesitter")
    require("nvim-treesitter").install({ "html" })
  end,
  cmd = "Leet",
  lazy = not leetcode_config.is_leetcode(),
  after = function()
    require("leetcode").setup({
      arg = leetcode_config.get_leet_arg(),
      -- image_support = true, 활성화시 문제 wrap이 비활성화됨.
      lang = "typescript",
      -- lang = "javascript",
      -- lang = "python3",
      -- lang = "rust",
      injector = {
        ---@type table<lc.lang, lc.inject>
        ["rust"] = {
          before = { "#![allow(dead_code)]", "fn main(){}", "struct Solution;" },
        },
      },
      hooks = {
        ---@type fun(question: lc.ui.Question)[]
        ["question_enter"] = {
          function(question)
            if question.lang ~= "rust" then
              return
            end

            local problem_dir = vim.fn.stdpath("data") .. "/leetcode/Cargo.toml"
            local content = [[
              [package]
              name = "leetcode"
              edition = "2024"

              [lib]
              name = "%s"
              path = "%s"
            ]]

            local file = io.open(problem_dir, "w")

            if file then
              local formatted = (content:gsub(" +", "")):format(question.q.frontend_id, question:path())
              file:write(formatted)
              file:close()
            else
              print("Failed to open file: " .. problem_dir)
            end
          end,
        },
      },
    })
  end,
}
