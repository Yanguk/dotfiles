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
  "https://github.com/nvim-lua/plenary.nvim", -- leetcode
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
      blink_cmp = { enabled = true },
      gitsigns = true,
      leap = true,
      lsp_trouble = true,
      mini = { enabled = true },
      render_markdown = true,
      treesitter_context = true,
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

-- UIEnter 에 스스로 초기화하므로 시작할 때 로드 (ui2·cmdheight 는 10_options.lua)
now(function()
  add({ "https://github.com/rachartier/tiny-cmdline.nvim" })
  require("tiny-cmdline").setup({
    on_reposition = require("tiny-cmdline").adapters.blink, -- blink.cmp 메뉴를 플로팅 cmdline 에 맞춤
  })
end)

-- LspAttach 로 버퍼에 붙으므로 LSP(50_coding.lua)보다 먼저 로드
now_if_args(function()
  add({ "https://github.com/rachartier/tiny-inline-diagnostic.nvim" })
  require("tiny-inline-diagnostic").setup()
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
        desc = "Grep in directory",
        callback = function()
          local dir = require("oil").get_current_dir()
          if not dir then
            return
          end

          vim.ui.input({ prompt = "Grep: " }, function(input)
            if not input or input == "" then
              return
            end

            -- magic 을 꺼서 검색어의 %, #, | 를 그대로 넘긴다
            vim.cmd.grep({
              args = { "-e", vim.fn.shellescape(input), "--", vim.fn.shellescape(dir) },
              bang = true,
              magic = { file = false, bar = false },
              mods = { silent = true },
            })

            if vim.tbl_isempty(vim.fn.getqflist()) then
              vim.notify("검색 결과 없음: " .. input)
            else
              vim.cmd("botright copen")
            end
          end)
        end,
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

-- quickfix 를 편집 가능하게. 여러 파일 바꾸기는 :silent grep! 검색어 → <Leader>q → :%s/a/b/ → :w
later(function()
  add({ "https://github.com/stevearc/quicker.nvim" })
  require("quicker").setup({
    keys = {
      {
        ">",
        function()
          require("quicker").expand({ before = 2, after = 2, add_to_existing = true })
        end,
        desc = "Expand quickfix context",
      },
      {
        "<",
        function()
          require("quicker").collapse()
        end,
        desc = "Collapse quickfix context",
      },
    },
  })
end)

later(function()
  add({ "https://github.com/folke/trouble.nvim" })
  require("trouble").setup({})
end)

-- 편집 ========================================================================

-- 스스로 지연 로드한다. 키맵은 20_keymaps.lua
add({ "https://codeberg.org/andyg/leap.nvim" })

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

-- ASCII 다이어그램 그리기. 처음 켤 때 로드 (lua/diagram.lua)
register({ "https://github.com/jbyuki/venn.nvim" })
vim.api.nvim_create_user_command("Venn", function()
  require("diagram").toggle()
end, { desc = "Toggle diagram drawing" })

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

-- 도구 ========================================================================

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
