-- :MasonToolsInstall 등으로 설치/업데이트


return {
  "mason-tool-installer.nvim",
  src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
  cmd = { "MasonToolsInstall", "MasonToolsInstallSync", "MasonToolsUpdate", "MasonToolsUpdateSync", "MasonToolsClean" },
  after = function()
    require("mason-tool-installer").setup({
      ensure_installed = {
        "clangd",
        "zls",
        "beautysh",
        "bash-language-server",
        "docker-compose-language-service",
        "dockerfile-language-server",
        "eslint-lsp",
        -- "graphql-language-service-cli",
        "lua-language-server",
        "nil",
        "prettierd",
        "prisma-language-server",
        -- "python-lsp-server",
        "rust-analyzer",
        "shfmt",
        "stylua",
        "tailwindcss-language-server",
        "taplo",
        "terraform-ls",
        "typescript-language-server",
        "tsc",
        "yaml-language-server",
        "yamlfmt",
        "tinymist"
      },
    })
  end,
}
