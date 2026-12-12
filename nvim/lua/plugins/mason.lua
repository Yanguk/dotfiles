return {
  "mason.nvim",
  src = "https://github.com/mason-org/mason.nvim",
  cmd = "Mason",
  beforeAll = function()
    -- LSP 서버·포매터를 찾도록 mason 설치 경로만 먼저 PATH 에 추가 (mason 자체는 :Mason 때 로드)
    vim.env.PATH = vim.fn.stdpath("data") .. "/mason/bin:" .. vim.env.PATH
  end,
  after = function()
    require("mason").setup({
      ui = {
        border = "rounded",
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    })
  end,
}
