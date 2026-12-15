-- 릴리스 태그를 따라가면 미리 빌드된 바이너리를 자동으로 내려받음
vim.pack.add(
  { { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("*") } },
  { load = function() end }
)

local group = vim.api.nvim_create_augroup("user_blink_load", { clear = true })

local function load()
  vim.api.nvim_clear_autocmds({ group = group }) -- 한 번만 로드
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

-- render-markdown.lua 도 이 그룹을 실행해 blink 를 먼저 로드한다
vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter" }, { group = group, callback = load })
