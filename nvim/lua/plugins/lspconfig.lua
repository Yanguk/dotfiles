-- cSpell:disable

return {
  "nvim-lspconfig",
  src = "https://github.com/neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  after = function()
    -- winbar: navic 이 붙은 버퍼를 보여주는 창에만 표시 (다른 플러그인이 정한 winbar 는 건드리지 않음)
    local navic_winbar = " %{%v:lua.require'nvim-navic'.get_location()%}"

    local function update_winbar(win)
      local navic = package.loaded["nvim-navic"]
      local wo = vim.wo[win][0]

      if navic and navic.is_available(vim.api.nvim_win_get_buf(win)) then
        wo.winbar = navic_winbar
      elseif wo.winbar == navic_winbar then
        wo.winbar = ""
      end
    end

    vim.api.nvim_create_autocmd("BufWinEnter", {
      group = vim.api.nvim_create_augroup("user_navic_winbar", { clear = true }),
      callback = function()
        update_winbar(vim.api.nvim_get_current_win())
      end,
    })

    -- LSP semantic tokens 전역 비활성화 (나중에 붙는 클라이언트 포함)
    vim.lsp.semantic_tokens.enable(false)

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

            for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
              update_winbar(win)
            end
          end
        end
      end,
    })

    local eslint_base_on_attach = vim.lsp.config.eslint.on_attach
    local pyright_python_paths = {} -- root_dir → uv python 경로 (없으면 false)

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
      pyright = {
        -- uv python find 를 비동기로 돌려 결과를 루트별로 캐시한 뒤 시작 (before_init 에서 동기 실행하면 UI 가 멈춤)
        root_dir = function(bufnr, on_dir)
          local root = vim.fs.root(bufnr, vim.lsp.config.pyright.root_markers)
          local key = root or ""

          if pyright_python_paths[key] then
            return on_dir(root)
          end

          local cwd = root or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
          local ok = pcall(vim.system, { "uv", "python", "find" }, { cwd = cwd, text = true }, function(result)
            pyright_python_paths[key] = result.code == 0 and vim.trim(result.stdout) or false
            vim.schedule(function()
              on_dir(root)
            end)
          end)

          -- uv 가 없으면 바로 시작
          if not ok then
            pyright_python_paths[key] = false
            on_dir(root)
          end
        end,
        before_init = function(_, config)
          local python_path = pyright_python_paths[config.root_dir or ""]

          if python_path and python_path ~= "" then
            config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
              python = { pythonPath = python_path },
            })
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
