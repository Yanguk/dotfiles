-- ┌───────────────────────┐
-- │ UI·편집·도구 플러그인 │
-- └───────────────────────┘
--
-- 언어 관련 플러그인은 50_coding.lua, 키맵은 20_keymaps.lua
-- now, later, on_event 등의 의미는 init.lua 참고

local add, register = vim.pack.add, Config.register
local now, later, now_if_args = Config.now, Config.later, Config.now_if_args
local on_event = Config.on_event

-- 라이브러리 ==================================================================

add({
  "https://github.com/nvim-tree/nvim-web-devicons", -- 파일 아이콘 (statusline, tabline, oil, snacks 등)
  "https://github.com/nvim-lua/plenary.nvim", -- octo, todo-comments, leetcode
  "https://github.com/MunifTanjim/nui.nvim", -- hunk, leetcode
})

-- UI ==========================================================================

now(function()
  add({ { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } })

  require("catppuccin").setup({
    flavour = "auto",
    background = { -- :h background
      light = "latte",
      dark = "mocha",
    },
    -- transparent_background = true,
    -- auto_integrations 는 시작마다 설치된 플러그인을 훑으므로 직접 지정
    auto_integrations = false,
    integrations = {
      aerial = true,
      blink_cmp = { enabled = true },
      gitsigns = true,
      leap = true,
      grug_far = true,
      lsp_trouble = true,
      mini = { enabled = true },
      navic = { enabled = true },
      nvim_surround = true,
      octo = true,
      render_markdown = true,
      snacks = true,
      which_key = true,
    },
    custom_highlights = {
      MiniStatuslineRecording = { fg = "#ff9e64" }, -- 30_mini.lua
    },
    lsp_styles = {
      underlines = {
        errors = { "undercurl" },
        warnings = { "undercurl" },
        hints = { "undercurl" },
        information = { "undercurl" },
        ok = { "undercurl" },
      },
    },
  })

  vim.cmd.colorscheme("catppuccin-nvim")
end)

now(function()
  add({ "https://github.com/folke/snacks.nvim" })

  ---@type snacks.Config
  local opts = {
    -- your configuration comes here
    -- or leave it empty to use the default settings
    -- refer to the configuration section below
    bigfile = { enabled = true },
    bufdelete = { enabled = true },
    dashboard = {
      enabled = true,
      preset = {
        header = [[
 ／|_      
(o o /     
 |.   ~.   
 じしf_,)ノ]],
        keys = {
          {
            icon = " ",
            key = "f",
            desc = "Find File",
            action = function()
              require("fff").find_files()
            end,
          },
          {
            icon = " ",
            key = "g",
            desc = "Find Text",
            action = function()
              require("fff").live_grep()
            end,
          },
          { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
          {
            icon = " ",
            key = "c",
            desc = "Config",
            action = function()
              require("fff").find_files_in_dir(vim.fn.stdpath("config"))
            end,
          },
          { icon = "󰚰 ", key = "U", desc = "Pack Update", action = ":packupdate" },
          {
            icon = "󰃢 ",
            key = "C",
            desc = "Pack Clean",
            action = function()
              -- 지울 게 없으면 :packdel 이 E5809 를 던지므로 알림으로 바꾼다
              local ok, err = pcall(vim.cmd, "packdel ++all")

              if ok then
                return
              end
              if tostring(err):find("E5809") then
                vim.notify("정리할 플러그인 없음", vim.log.levels.INFO)
                return
              end
              error(err, 0)
            end,
          },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },
      sections = {
        { section = "header" },
        { title = "MRU", padding = 1 },
        { section = "recent_files", cwd = true, limit = 10, padding = 1 },
        { title = "Bookmarks", padding = 1 },
        { section = "keys", padding = 2 },
      },
      formats = {
        key = function(item)
          return { { "[", hl = "special" }, { item.key, hl = "key" }, { "]", hl = "special" } }
        end,
      },
    },
    -- explorer = { enabled = true },
    image = {
      enabled = true,
      doc = {
        -- in .css, issue
        enabled = false,
      },
    },
    indent = {
      enabled = false,
      indent = {
        char = "▏",
      },
      animate = {
        enabled = false,
      },
      scope = {
        enabled = true,
        char = "▏",
      },
    },
    input = {
      enabled = true,
      relative = "cursor",
    },
    picker = { enabled = true },
    notifier = { enabled = true },
    quickfile = { enabled = true },
    scroll = { enabled = false },
    statuscolumn = { enabled = true },
    terminal = { enabled = true },
    zen = {
      enabled = true,
      -- toggles = {
      --   dim = false,
      -- },
    },
    styles = {
      input = {
        relative = "cursor",
        row = -3,
      },
    },
  }

  require("snacks").setup(opts)
end)

-- UIEnter 에 스스로 초기화하므로 시작할 때 로드 (ui2·cmdheight 는 10_options.lua)
now(function()
  add({ "https://github.com/rachartier/tiny-cmdline.nvim" })
  require("tiny-cmdline").setup({
    on_reposition = require("tiny-cmdline").adapters.blink, -- blink.cmp 메뉴를 플로팅 cmdline 에 맞춤
  })
end)

later(function()
  add({ "https://github.com/folke/which-key.nvim" })
  require("which-key").setup()
  require("which-key").add(Config.leader_groups)
end)

later(function()
  add({ "https://github.com/sphamba/smear-cursor.nvim" })
  require("smear_cursor").setup({ -- Default  Range
    -- faster config
    stiffness = 0.8, -- 0.6      [0, 1]
    trailing_stiffness = 0.5, -- 0.4      [0, 1]
    stiffness_insert_mode = 0.7, -- 0.5      [0, 1]
    trailing_stiffness_insert_mode = 0.7, -- 0.5      [0, 1]
    damping = 0.8, -- 0.65     [0, 1]
    damping_insert_mode = 0.8, -- 0.7      [0, 1]
    distance_stop_animating = 0.5, -- 0.1      > 0
    -- tiny-cmdline 플로팅 cmdline 과 좌표가 안 맞아 cmdline 진입 시 smear 끔
    smear_to_cmd = false,
  })
end)

-- LspAttach 로 버퍼에 붙으므로 LSP(50_coding.lua)보다 먼저 로드
now_if_args(function()
  add({ "https://github.com/rachartier/tiny-inline-diagnostic.nvim" })
  require("tiny-inline-diagnostic").setup()
end)

later(function()
  add({ "https://github.com/folke/todo-comments.nvim" })
  require("todo-comments").setup()
end)

later(function()
  add({ { src = "https://github.com/eero-lehtinen/oklch-color-picker.nvim", version = vim.version.range("*") } })
  require("oklch-color-picker").setup({ highlight = { enabled = false } })
end)

-- 파일·검색 ===================================================================

now(function()
  add({ "https://github.com/dmtrKovalenko/fff.nvim" })
  require("fff").setup({
    layout = {
      prompt_position = "top",
    },
  })
end)

-- `nvim <디렉터리>` 로 열면 바로 로드
local oil_when = vim.fn.isdirectory(vim.fn.argv(0, -1)) == 1 and now or later

oil_when(function()
  add({ "https://github.com/stevearc/oil.nvim" })

  local git_status = require("oil-git-status")
  local detail = false

  -- Clear git status cache on refresh
  local refresh = require("oil.actions").refresh
  local orig_refresh = refresh.callback
  refresh.callback = function(...)
    git_status.reset()
    orig_refresh(...)
  end

  ---@module 'oil'
  ---@type oil.SetupOpts
  local opts = {
    use_default_keymaps = false,
    keymaps = {
      ["g?"] = "actions.show_help",
      ["<CR>"] = "actions.select",
      -- ["<C-y>"] = "actions.select",
      -- ["<C-s>"] = { "actions.select", opts = { vertical = true }, desc = "Open the entry in a vertical split" },
      -- ["<C-h>"] = { "actions.select", opts = { horizontal = true }, desc = "Open the entry in a horizontal split" },
      -- ["<C-t>"] = { "actions.select", opts = { tab = true }, desc = "Open the entry in new tab" },
      ["<C-p>"] = "actions.preview",
      -- ["<C-c>"] = "actions.close",
      ["<C-[>"] = "actions.close",
      -- ["<C-l>"] = "actions.refresh",
      ["<C-r>"] = "actions.refresh",
      ["-"] = "actions.parent",
      ["_"] = "actions.open_cwd",
      ["`"] = "actions.cd",
      ["~"] = { "actions.cd", opts = { scope = "tab" }, desc = ":tcd to the current oil directory" },
      -- ["gs"] = "actions.change_sort",
      -- ["gx"] = "actions.open_external",
      ["g."] = "actions.toggle_hidden",
      ["g\\"] = "actions.toggle_trash",
      ["gd"] = {
        desc = "Toggle file detail view",
        callback = function()
          detail = not detail

          if detail then
            require("oil").set_columns({ "icon", "permissions", "size", "mtime" })
          else
            require("oil").set_columns({ "icon" })
          end
        end,
      },
      ["gs"] = {
        callback = function()
          -- get the current directory
          local prefills = { paths = require("oil").get_current_dir() }

          local grug_far = require("grug-far")
          -- instance check
          if not grug_far.has_instance("explorer") then
            grug_far.open({
              instanceName = "explorer",
              prefills = prefills,
              staticTitle = "Find and Replace from Explorer",
            })
          else
            grug_far.get_instance("explorer"):open()
            -- updating the prefills without clearing the search and other fields
            grug_far.get_instance("explorer"):update_input_values(prefills, false)
          end
        end,
        desc = "oil: Search in directory",
      },
    },
    view_options = {
      is_hidden_file = git_status.is_hidden_file,
    },
    -- delete_to_trash = true,
    lsp_file_methods = {
      autosave_changes = "unmodified",
    },
  }

  require("oil").setup(opts)
end)

later(function()
  add({ "https://github.com/MagicDuck/grug-far.nvim" })
  require("grug-far").setup({})
end)

later(function()
  add({ "https://github.com/folke/trouble.nvim" })
  require("trouble").setup({})
end)

later(function()
  add({ "https://github.com/stevearc/aerial.nvim" })
  require("aerial").setup()
end)

-- 오래 안 쓴 버퍼 자동 정리
later(function()
  add({ "https://github.com/axkirillov/hbac.nvim" })
  require("hbac").setup()
end)

-- 편집 ========================================================================

-- 스스로 지연 로드한다. 키맵은 20_keymaps.lua
add({ "https://codeberg.org/andyg/leap.nvim" })

later(function()
  add({ { src = "https://github.com/kylechui/nvim-surround", version = vim.version.range("*") } })
  require("nvim-surround").setup()
end)

later(function()
  add({ "https://github.com/windwp/nvim-autopairs" })
  require("nvim-autopairs").setup({ disable_filetype = { "markdown" } })
end)

later(function()
  add({ { src = "https://github.com/andrewferrier/debugprint.nvim", version = vim.version.range("*") } })

  local js = {
    left = 'console.log("',
    right = '")',
    mid_var = '", ',
    right_var = ")",
  }

  require("debugprint").setup({
    print_tag = "DEBUG_💥",
    filetypes = {
      ["typescript"] = js,
      ["typescriptreact"] = js,
      ["tsx"] = js,
      ["javascript"] = js,
      ["javascriptreact"] = js,
      ["jsx"] = js,
    },
  })
end)

-- ASCII 다이어그램 그리기 (:Venn)
register({ "https://github.com/nvimtools/hydra.nvim", "https://github.com/jbyuki/venn.nvim" })
on_event("CmdUndefined~Venn", function()
  vim.cmd.packadd("hydra.nvim")
  vim.cmd.packadd("venn.nvim")
  require("diagram").setup()
end)

-- Git·JJ ======================================================================

now_if_args(function()
  add({ "https://github.com/lewis6991/gitsigns.nvim" })
  require("gitsigns").setup({
    current_line_blame_opts = {
      delay = 200,
    },
    on_attach = function(bufnr)
      local gitsigns = require("gitsigns")

      local function map(mode, l, r, opts)
        opts = opts or {}
        opts.buf = bufnr
        vim.keymap.set(mode, l, r, opts)
      end

      -- Navigation
      map("n", "]c", function()
        if vim.wo.diff then
          vim.cmd.normal({ "]c", bang = true })
        else
          gitsigns.nav_hunk("next")
        end
      end, { desc = "Next hunk or diff change" })

      map("n", "[c", function()
        if vim.wo.diff then
          vim.cmd.normal({ "[c", bang = true })
        else
          gitsigns.nav_hunk("prev")
        end
      end, { desc = "Previous hunk or diff change" })

      -- Actions
      map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "Stage current hunk" })
      map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "Reset current hunk" })
      map("v", "<leader>hs", function()
        gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, { desc = "Stage selected hunk" })
      map("v", "<leader>hr", function()
        gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
      end, { desc = "Reset selected hunk" })
      map("n", "<leader>hS", gitsigns.stage_buffer, { desc = "Stage entire buffer" })

      map("n", "<leader>hR", gitsigns.reset_buffer, { desc = "Reset entire buffer" })
      map("n", "<leader>hp", gitsigns.preview_hunk, { desc = "Preview current hunk" })
      map("n", "<leader>hi", gitsigns.preview_hunk_inline, { desc = "Preview current hunk inline" })

      map("n", "<leader>hb", function()
        gitsigns.blame_line({ full = true })
      end, { desc = "Blame current line (detailed)" })
      map("n", "<leader>tb", gitsigns.toggle_current_line_blame, { desc = "Toggle current line blame" })
      map("n", "<leader>hd", gitsigns.diffthis, { desc = "Show diff for current file" })
      map("n", "<leader>hD", function()
        gitsigns.diffthis("~")
      end, { desc = "Show diff against the index" })

      -- Text object
      map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", { desc = "Select hunk text object" })
    end,
  })
end)

later(function()
  add({ "https://github.com/HotThoughts/jjui.nvim" })
  require("jjui").setup()
end)

-- jj 의 diff-editor, merge-editor 가 `nvim -c "명령"` 으로 부르므로 later 로는 늦다 (~/.config/jj/config.toml)
register({ "https://github.com/julienvincent/hunk.nvim" })
on_event("CmdUndefined~HunkDiff*", function()
  vim.cmd.packadd("hunk.nvim")
  require("hunk").setup()
end)

register({ "https://github.com/rafikdraoui/jj-diffconflicts" })
on_event("CmdUndefined~JJDiffConflicts", function()
  vim.cmd.packadd("jj-diffconflicts")
end)

register({ "https://github.com/pwntester/octo.nvim" })
on_event("CmdUndefined~Octo", function()
  vim.cmd.packadd("octo.nvim")
  require("octo").setup({ picker = "snacks" })
end)

-- 도구 ========================================================================

later(function()
  add({ "https://github.com/folke/sidekick.nvim" })
  require("sidekick").setup({
    cli = {
      mux = {
        enabled = false,
        -- enabled = true,
        -- backend = "zmx",
      },
    },
    nes = { enabled = false },
  })
end)

register({ "https://github.com/marcocofano/excalidraw.nvim" })
on_event("CmdUndefined~Excalidraw", function()
  vim.cmd.packadd("excalidraw.nvim")
  require("excalidraw").setup({ storage_dir = "~/3_vaults/yanguk/_excalidraw" })
end)

register({ "https://github.com/brianhuster/live-preview.nvim" })
on_event("CmdUndefined~LivePreview", function()
  vim.cmd.packadd("live-preview.nvim")
  require("livepreview.config").set({
    browser = "open -a 'Google Chrome'",
  })
end)

-- `nvim leetcode.nvim` 으로 실행하면 leetcode 모드로 시작
local leet_arg = "leetcode.nvim"

local load_leetcode = function()
  vim.cmd.packadd("leetcode.nvim")
  require("leetcode").setup({
    arg = leet_arg,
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

  -- 문제 본문용 파서 (이미 있으면 아무것도 안 함)
  later(function()
    require("nvim-treesitter").install({ "html" })
  end)
end

register({ "https://github.com/kawre/leetcode.nvim" })
if vim.fn.argv(0, -1) == leet_arg then
  now(load_leetcode)
else
  on_event("CmdUndefined~Leet", load_leetcode)
end
