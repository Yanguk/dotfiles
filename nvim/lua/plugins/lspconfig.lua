-- cSpell:disable

return {
  "nvim-lspconfig",
  src = "https://github.com/neovim/nvim-lspconfig",
  lazy = false,
  after = function()
    -- 모든 LSP 클라이언트 공통 (rustaceanvim 포함)
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
      callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not client then
          return
        end

        local bufnr = args.buf

        if client:supports_method("textDocument/inlayHint") then
          vim.keymap.set("n", "<leader>ih", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
          end, { buf = bufnr, desc = "toggle [I]nlay [H]ints" })
        end

        if client:supports_method("textDocument/documentSymbol") then
          require("lz.n").trigger_load("nvim-navic")
          local navic_ok, navic = pcall(require, "nvim-navic")

          if navic_ok then
            navic.attach(client, bufnr)
          end
        end
      end,
    })

    local eslint_base_on_attach = vim.lsp.config.eslint.on_attach

    -- set server config
    local server_configs = {
      lua_ls = {},
      zls = {},
      yamlls = {},
      -- graphql = {},
      prismals = {},
      docker_compose_language_service = {},
      dockerls = {},
      nil_ls = {},
      terraformls = {},
      pyright = {
        before_init = function(_, config)
          local python_path = vim.fn.trim(vim.fn.system("uv python find 2>/dev/null"))

          if python_path ~= "" and vim.fn.executable(python_path) == 1 then
            config.settings = config.settings or {}
            config.settings.python = config.settings.python or {}
            config.settings.python.pythonPath = python_path
          end
        end,
        handlers = {
          ["$/progress"] = function() end,
        },
      },
      codebook = {},
      biome = {},
      -- TypeScript 7 네이티브 LSP (tsc --lsp)
      tsc = {
        settings = {
          ["js/ts"] = {
            inlayHints = {
              parameterNames = { enabled = "all" },
            },
            preferences = {
              importModuleSpecifier = "non-relative",
            },
          },
        },
      },
      kotlin_lsp = {},
      eslint = {
        on_attach = function(client, bufnr)
          if eslint_base_on_attach then
            -- 그룹은 유지하고 이 버퍼의 autocmd 만 교체 (clear=true 면 다른 버퍼의 자동 수정이 사라짐)
            local group = vim.api.nvim_create_augroup("eslint_auto_fix", { clear = false })
            vim.api.nvim_clear_autocmds({ group = group, buf = bufnr })

            eslint_base_on_attach(client, bufnr)

            vim.api.nvim_create_autocmd("BufWritePre", {
              group = group,
              buf = bufnr,
              command = "LspEslintFixAll",
            })
          end
        end,
      },
      bashls = {
        filetypes = { "sh", "zsh", "bash" },
      },
      clangd = {
        capabilities = {
          offsetEncoding = "utf-16",
        },
      },
      -- volar = {
      --   filetypes = { "vue" },
      -- },
      tailwindcss = {
        settings = {
          tailwindCSS = {
            classFunctions = { "cva", "cx" },
          },
        },
      },
      sourcekit = {},
      tinymist = {
        settings = {
          formatterMode = "typstyle",
          exportPdf = "onType",
          semanticTokens = "disable",
        },
      },
    }

    -- setup lsp
    for name, opts in pairs(server_configs) do
      vim.lsp.config(name, opts)
      vim.lsp.enable(name)
    end
  end,
}
