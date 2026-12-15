-- ┌──────┐
-- │ 코딩 │
-- └──────┘
--
-- treesitter, LSP, 자동완성, 포맷, 언어별 플러그인

-- cSpell:disable
local add, register = vim.pack.add, Config.register
local now, later, now_if_args = Config.now, Config.later, Config.now_if_args
local on_event = Config.on_event

-- Treesitter ==================================================================

now(function()
  add({
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
    "https://github.com/bezhermoso/tree-sitter-ghostty",
  })

  Config.new_autocmd("FileType", "*", function(ev)
    require("treesitter-auto").start(ev.buf, ev.match)
  end, "Start treesitter")
end)

-- LSP =========================================================================

-- 서버별 설정은 after/lsp/<이름>.lua
now_if_args(function()
  add({
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/SmiteshP/nvim-navic",
  })

  local navic = require("nvim-navic")
  navic.setup({ highlight = true })

  -- winbar: navic 이 붙은 버퍼를 보여주는 창에만 표시 (다른 플러그인이 정한 winbar 는 건드리지 않음)
  local navic_winbar = " %{%v:lua.require'nvim-navic'.get_location()%}"

  local function update_winbar(win)
    local wo = vim.wo[win][0]

    if navic.is_available(vim.api.nvim_win_get_buf(win)) then
      wo.winbar = navic_winbar
    elseif wo.winbar == navic_winbar then
      wo.winbar = ""
    end
  end

  Config.new_autocmd("BufWinEnter", "*", function()
    update_winbar(vim.api.nvim_get_current_win())
  end, "navic winbar")

  -- 모든 LSP 클라이언트 공통 (rustaceanvim 포함)
  Config.new_autocmd("LspAttach", "*", function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then
      return
    end

    if client:supports_method("textDocument/inlayHint") then
      vim.keymap.set("n", "<Leader>ih", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
      end, { buf = ev.buf, desc = "Toggle inlay hints" })
    end

    if client:supports_method("textDocument/documentSymbol") then
      navic.attach(client, ev.buf)

      for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
        update_winbar(win)
      end
    end

    if client.name == "eslint" then
      -- 이 버퍼의 autocmd 만 교체 (clear = true 면 다른 버퍼의 자동 수정이 사라짐)
      local group = vim.api.nvim_create_augroup("eslint_auto_fix", { clear = false })
      vim.api.nvim_clear_autocmds({ group = group, buf = ev.buf })
      vim.api.nvim_create_autocmd("BufWritePre", { group = group, buf = ev.buf, command = "LspEslintFixAll" })
    end
  end, "LSP attach")

  -- semantic tokens 전역 비활성화 (나중에 붙는 클라이언트 포함)
  vim.lsp.semantic_tokens.enable(false)

  vim.lsp.enable({
    "bashls",
    "biome",
    "clangd",
    "codebook",
    "docker_compose_language_service",
    "dockerls",
    "eslint",
    "lua_ls",
    "nil_ls",
    "prismals",
    "pyright",
    "sourcekit",
    "tailwindcss",
    "tinymist",
    "tsc", -- TypeScript 7 네이티브 LSP (tsc --lsp)
    "yamlls",
    "zls",
  })
end)

-- 자동완성 ====================================================================

add({ "https://github.com/rafamadriz/friendly-snippets" }) -- blink.cmp 스니펫

-- 릴리스 태그를 따라가면 미리 빌드된 바이너리를 자동으로 내려받음
register({ { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("*") } })

local load_blink = function()
  if package.loaded["blink.cmp"] then
    return
  end

  vim.cmd.packadd("blink.cmp")

  ---@module 'blink.cmp'
  ---@type blink.cmp.Config
  local opts = {
    keymap = {
      preset = "default",
      -- ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
      -- ["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
      -- ["<C-b>"] = { "scroll_documentation_up", "fallback" },
      -- ["<C-f>"] = { "scroll_documentation_down", "fallback" },
      -- ["<C-e>"] = { "hide" },
      -- ["<C-y>"] = { "select_and_accept" },
      -- ["<C-p>"] = { "select_prev", "fallback" },
      -- ["<C-n>"] = { "select_next", "fallback" },
      -- ["<Tab>"] = { "snippet_forward", "fallback" },
      -- ["<S-Tab>"] = { "snippet_backward", "fallback" },
      -- ["<Up>"] = { "select_prev", "fallback" },
      -- ["<Down>"] = { "select_next", "fallback" },
    },
    sources = {
      per_filetype = {
        lua = { inherit_defaults = true, "lazydev" },
      },
      default = {
        "lsp",
        "path",
        "snippets",
        "buffer",
        -- "copilot",
      },
      providers = {
        -- copilot = {
        --   name = "copilot",
        --   module = "blink-copilot",
        --   score_offset = 100,
        --   async = true,
        -- },
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          -- make lazydev completions top priority (see `:h blink.cmp`)
          score_offset = 100,
        },
      },
    },
    completion = {
      menu = {
        draw = {
          treesitter = { "lsp" },
        },
      },
      documentation = {
        auto_show = true,
      },
    },
  }

  require("blink.cmp").setup(opts)
end

on_event("InsertEnter,CmdlineEnter", load_blink)

-- 포맷 ========================================================================

later(function()
  add({ "https://github.com/stevearc/conform.nvim" })

  -- 가장 가까운 package.json 옆에 biome 설정이 있으면 biome, 없으면 prettier
  local function jsTsFormatter(bufnr)
    local root = vim.fs.root(bufnr, "package.json")

    if root and (vim.uv.fs_stat(root .. "/biome.json") or vim.uv.fs_stat(root .. "/biome.jsonc")) then
      return { "biome-check" }
    end

    return { "prettier" }
  end

  local command = vim.api.nvim_create_user_command

  command("FormatDisable", function(args)
    if args.bang then
      -- FormatDisable! will disable formatting just for this buffer
      vim.b.disable_autoformat = true
    else
      vim.g.disable_autoformat = true
    end
  end, {
    desc = "Disable autoformat-on-save",
    bang = true,
  })

  command("FormatEnable", function()
    vim.b.disable_autoformat = false
    vim.g.disable_autoformat = false
  end, {
    desc = "Enable autoformat-on-save",
  })

  command("FormatToggle", function()
    if vim.g.disable_autoformat then
      vim.g.disable_autoformat = false
      vim.b.disable_autoformat = false
      vim.notify("Autoformat Enabled")
    else
      vim.g.disable_autoformat = true
      vim.b.disable_autoformat = true
      vim.notify("Autoformat Disabled")
    end
  end, {
    desc = "Toggle autoformat-on-save",
  })

  command("Format", function(args)
    local range = nil

    if args.count ~= -1 then
      local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
      range = {
        start = { args.line1, 0 },
        ["end"] = { args.line2, end_line:len() },
      }
    end

    require("conform").format({ async = true, lsp_format = "fallback", range = range })
  end, { range = true })

  require("conform").setup({
    formatters_by_ft = {
      lua = { "stylua" },
      javascript = jsTsFormatter,
      typescript = jsTsFormatter,
      javascriptreact = jsTsFormatter,
      typescriptreact = jsTsFormatter,
      markdown = { "prettier" },
      html = { "prettier" },
      json = { "prettier" },
      jsonc = { "prettier" },
      css = { "prettier" },

      -- racket = { "raco" },
      sh = { "shfmt" },
      zsh = { "shfmt" },
      -- rust = { "rustfmt" }, @deprecated
      -- c = { "clang_format" },

      toml = { "taplo" },
      yaml = { "yamlfmt" },
      zig = { "zigfmt" },
      nix = { "nixfmt" },
    },
    format_on_save = function(bufnr)
      -- Disable with a global or buffer-local variable
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return
      end

      return { timeout_ms = 1000, lsp_format = "fallback" }
    end,
  })

  vim.cmd("FormatDisable")
end)

-- Markdown ====================================================================

register({ { src = "https://github.com/obsidian-nvim/obsidian.nvim", version = vim.version.range("*") } })

local load_obsidian = function()
  if package.loaded["obsidian"] then
    return
  end

  vim.cmd.packadd("obsidian.nvim")

  ---@module 'obsidian'
  ---@type obsidian.config
  local opts = {
    legacy_commands = false,
    ui = { enable = false },
    workspaces = {
      {
        name = "personal",
        path = "~/3_vaults/yanguk",
      },
    },
    daily_notes = {
      -- Optional, if you keep daily notes in a separate directory.
      folder = "calendar",
      -- date_format = "%Y-%m-%d",
      -- -- Optional, if you want to change the date format of the default alias of daily notes.
      -- alias_format = "%B %-d, %Y",
      -- -- Optional, default tags to add to each new daily note created.
      -- default_tags = { "daily-notes" },
      -- -- Optional, if you want to automatically insert a template from your template directory like 'daily.md'
      -- template = nil,
    },
    notes_subdir = "scratch",
    -- see below for full list of options 👇
    footer = {
      enabled = false,
    },
  }

  require("obsidian").setup(opts)
end

on_event("CmdUndefined~Obsidian", load_obsidian)
on_event("FileType~markdown", function()
  load_obsidian()
  -- 지금 처리 중인 FileType 은 방금 등록된 autocmd 에 전달되지 않으므로 첫 버퍼에 다시 실행
  vim.api.nvim_exec_autocmds("FileType", { group = "obsidian_setup", buf = 0, modeline = false })
end)

register({ "https://github.com/MeanderingProgrammer/render-markdown.nvim" })
on_event("FileType~markdown", function()
  -- plugin/ 이 packadd 시점에 g:render_markdown_config 로 setup 하고 현재 버퍼에 바로 attach 하므로,
  -- 그 뒤에 setup 하면 첫 버퍼는 기본 설정으로 붙는다. 설정은 여기서 넘긴다
  vim.g.render_markdown_config = {
    completions = { blink = { enabled = true } },
    anti_conceal = {
      enabled = false,
    },
  }

  -- blink 소스 등록은 첫 attach 때 한 번만 시도하므로 blink 를 먼저 로드
  load_blink()

  vim.cmd.packadd("render-markdown.nvim")
end)

-- 언어별 ======================================================================

-- ftplugin 으로 스스로 지연 로드한다
add({ { src = "https://github.com/mrcjkb/rustaceanvim", version = vim.version.range("*") } })

register({ "https://github.com/saecki/crates.nvim" })
on_event("BufRead~Cargo.toml", function()
  vim.cmd.packadd("crates.nvim")
  require("crates").setup()
end)

register({ "https://github.com/folke/lazydev.nvim" })
on_event("FileType~lua", function()
  vim.cmd.packadd("lazydev.nvim")
  require("lazydev").setup({
    library = {
      -- See the configuration section for more details
      -- Load luvit types when the `vim.uv` word is found
      { path = "${3rd}/luv/library", words = { "vim%.uv" } },
    },
  })
end)

register({ "https://github.com/windwp/nvim-ts-autotag" })
on_event("FileType~typescript,javascript,javascriptreact,typescriptreact,html,markdown", function()
  vim.cmd.packadd("nvim-ts-autotag")
  require("nvim-ts-autotag").setup()
  vim.api.nvim_exec_autocmds("FileType", { group = "nvim_ts_xmltag", buf = 0, modeline = false }) -- 첫 버퍼
end)

register({ "https://github.com/dmmulroy/ts-error-translator.nvim" })
on_event("FileType~typescript,typescriptreact", function()
  vim.cmd.packadd("ts-error-translator.nvim")
  require("ts-error-translator").setup()
end)

register({ { src = "https://github.com/chomosuke/typst-preview.nvim", version = vim.version.range("1.*") } })
on_event("FileType~typst", function()
  vim.cmd.packadd("typst-preview.nvim")
  require("typst-preview").setup({
    open_cmd = 'open -a "Google Chrome" %s',
  })
end)
