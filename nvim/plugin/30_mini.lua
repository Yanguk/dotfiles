-- ┌────────┐
-- │ mini.* │
-- └────────┘

local now, later, now_if_args = Config.now, Config.later, Config.now_if_args

now(function()
  require("mini.icons").setup()
  -- nvim-web-devicons 를 요구하는 플러그인(diffview 등)도 mini.icons 를 쓰게 한다
  MiniIcons.mock_nvim_web_devicons()
end)

now(function()
  local statusline = require("mini.statusline")
  local jj = require("jj-status")
  jj.setup()

  statusline.setup({
    content = {
      active = function()
        local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })

        return statusline.combine_groups({
          { hl = mode_hl, strings = { mode } },
          {
            hl = "MiniStatuslineDevinfo",
            strings = {
              statusline.is_truncated(100) and "" or jj.get(),
              statusline.section_diff({ trunc_width = 75 }),
              statusline.section_diagnostics({ trunc_width = 75 }),
              statusline.section_lsp({ trunc_width = 75 }),
            },
          },
          "%<",
          { hl = "MiniStatuslineFilename", strings = { statusline.section_filename({ trunc_width = 140 }) } },
          "%=",
          { hl = "MiniStatuslineFileinfo", strings = { statusline.section_fileinfo({ trunc_width = 120 }) } },
          {
            hl = mode_hl,
            strings = {
              statusline.section_searchcount({ trunc_width = 75 }),
              statusline.section_location({ trunc_width = 75 }),
            },
          },
        })
      end,
    },
  })
end)

now(function()
  require("mini.tabline").setup()
end)

-- 시작 화면. 맨 앞 글자를 누르면 바로 실행된다 (앞 글자는 대소문자 구분 없이 서로 달라야 함)
now(function()
  local starter = require("mini.starter")

  local function pack_clean()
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
  end

  local function item(name, action)
    return { name = name, action = action, section = "Bookmarks" }
  end

  starter.setup({
    evaluate_single = true,
    header = [[
 ／|_
(o o /
 |.   ~.
 じしf_,)ノ]],
    footer = "", -- jj change 는 statusline 에 있다. 비동기로 붙이면 가운데 정렬이 흔들린다
    items = {
      starter.sections.recent_files(9, true),
      item("e. Open Folder", "lua MiniFiles.open()"),
      item("f. Find File", "Pick files"),
      item("g. Find Text", "Pick grep_live"),
      item("d. Diff View", "DiffviewOpen"),
      item("l. LeetCode", "Leet"),
      item("n. New File", "enew | startinsert"),
      item("c. Config", function()
        MiniPick.builtin.files({ source = { cwd = vim.fn.stdpath("config") } })
      end),
      item("u. Pack Update", "packupdate"),
      item("x. Pack Clean", pack_clean),
      item("q. Quit", "qa"),
    },
    content_hooks = {
      starter.gen_hook.indexing("all", { "Bookmarks" }), -- 최근 파일에 번호
      starter.gen_hook.aligning("center", "center"),
    },
  })
end)

-- 파일 탐색기. 목록을 고친 뒤 = 로 적용하고, g? 로 키와 북마크를 본다
now_if_args(function()
  -- dotfile 은 기본으로 숨긴다. 상태를 filter 가 직접 읽어서 탐색기를 다시 열어도 유지된다
  local show_dotfiles = false

  local function filter(entry)
    return show_dotfiles or not vim.startswith(entry.name, ".")
  end

  require("mini.files").setup({
    content = { filter = filter },
    options = { permanent_delete = false }, -- 삭제 항목은 아래에서 macOS 휴지통으로 넘긴다
    windows = { preview = true, width_preview = 60 },
  })

  -- 커서 아래 파일을 새 분할 창에서 열고 탐색기를 닫는다
  local function open_split(cmd)
    local entry = MiniFiles.get_fs_entry()

    if not entry or entry.fs_type ~= "file" then
      return
    end

    local target = vim.api.nvim_win_call(MiniFiles.get_explorer_state().target_window, function()
      vim.cmd(cmd)
      return vim.api.nvim_get_current_win()
    end)

    MiniFiles.set_target_window(target)
    MiniFiles.go_in({ close_on_file = true })
  end

  local function with_path(callback)
    return function()
      local entry = MiniFiles.get_fs_entry()

      if entry then
        callback(entry.path)
      end
    end
  end

  local copy_path = with_path(function(path)
    vim.fn.setreg("+", path)
  end)

  Config.new_autocmd("User", "MiniFilesBufferCreate", function(ev)
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = ev.data.buf_id, desc = desc })
    end

    map("g.", function()
      show_dotfiles = not show_dotfiles
      MiniFiles.refresh({ content = { filter = filter } })
    end, "Toggle dotfiles")

    -- stylua: ignore start
    map("<C-s>", function() open_split("belowright split") end,  "Open in horizontal split")
    map("<C-v>", function() open_split("belowright vsplit") end, "Open in vertical split")
    -- stylua: ignore end

    map("gy", copy_path, "Copy path")
    map("gX", with_path(vim.ui.open), "Open with system app")
  end, "Add mini.files keymaps")

  -- mini.files 휴지통은 자동으로 비워지지 않고 같은 이름을 덮어쓰므로 macOS 휴지통으로 넘긴다
  Config.new_autocmd("User", "MiniFilesActionDelete", function(ev)
    local path = ev.data.to
    local ok, result = pcall(function()
      return vim.system({ "/usr/bin/trash", path }, { text = true }):wait()
    end)

    if not ok or result.code ~= 0 then
      local err = ok and result.stderr or result
      vim.notify(("휴지통으로 옮기지 못함: %s\n%s"):format(path, err), vim.log.levels.WARN)
    end
  end, "Move deleted entry to system trash")

  -- 탐색기에서 'c 처럼 눌러 이동
  Config.new_autocmd("User", "MiniFilesExplorerOpen", function()
    MiniFiles.set_bookmark("c", vim.fn.stdpath("config"), { desc = "Config" })
    MiniFiles.set_bookmark("p", vim.fn.stdpath("data") .. "/site/pack/core/opt", { desc = "Plugins" })
    MiniFiles.set_bookmark("w", vim.fn.getcwd, { desc = "Working directory" })
  end, "Add bookmarks")
end)

-- 변경 표시 (:h MiniDiff). jj colocated 레포는 git 인덱스가 @- 라서 git 소스로 @- 대비 diff 가 된다
later(function()
  require("mini.diff").setup()
end)

-- picker, vim.ui.select
later(function()
  require("mini.pick").setup()
  require("mini.extra").setup()
end)

-- vim.ui.input 을 커서 근처에 띄운다
later(function()
  require("mini.input").setup({ scope = "cursor" })
end)

later(function()
  require("mini.bufremove").setup()
end)

later(function()
  require("mini.trailspace").setup()
end)

-- 누른 키 다음에 올 수 있는 키맵 안내
later(function()
  local clue = require("mini.clue")

  clue.setup({
    window = { delay = 300, config = { width = 45 } },
    clues = {
      Config.leader_groups,
      clue.gen_clues.g(),
      clue.gen_clues.marks(),
      clue.gen_clues.registers(),
      clue.gen_clues.square_brackets(),
      clue.gen_clues.windows(),
      clue.gen_clues.z(),
    },
    triggers = {
      { mode = { "n", "x" }, keys = "<Leader>" },
      { mode = { "n", "x" }, keys = "g" },
      { mode = { "n", "x" }, keys = "z" },
      { mode = { "n", "x" }, keys = "[" },
      { mode = { "n", "x" }, keys = "]" },
      { mode = { "n", "x" }, keys = "'" },
      { mode = { "n", "x" }, keys = "`" },
      { mode = { "n", "x" }, keys = '"' },
      { mode = { "i", "c" }, keys = "<C-r>" },
      { mode = "n", keys = "<C-w>" },
    },
  })
end)

-- TODO, FIXME 등 강조
later(function()
  local function word(list, group)
    return {
      pattern = vim.tbl_map(function(w)
        return "%f[%w]()" .. w .. "():"
      end, list),
      group = group,
    }
  end

  require("mini.hipatterns").setup({
    highlighters = {
      fixme = word({ "FIXME", "FIX", "BUG" }, "MiniHipatternsFixme"),
      hack = word({ "HACK", "WARN", "WARNING" }, "MiniHipatternsHack"),
      todo = word({ "TODO" }, "MiniHipatternsTodo"),
      note = word({ "NOTE", "INFO", "PERF", "TEST" }, "MiniHipatternsNote"),
    },
  })
end)

-- 괄호·따옴표 자동 닫기 (markdown 은 after/ftplugin/markdown.lua 에서 끔)
later(function()
  require("mini.pairs").setup()
end)

-- vim-surround 방식 키 (:h MiniSurround-vim-surround-config). s 는 leap 이 쓴다
later(function()
  require("mini.surround").setup({
    mappings = {
      add = "ys",
      delete = "ds",
      find = "",
      find_left = "",
      highlight = "",
      replace = "cs",
      suffix_last = "",
      suffix_next = "",
    },
    search_method = "cover_or_next",
  })

  -- 비주얼 모드는 S, 줄 전체는 yss
  vim.keymap.del("x", "ys")
  vim.keymap.set("x", "S", [[:<C-u>lua MiniSurround.add('visual')<CR>]], { silent = true, desc = "Add surrounding" })
  vim.keymap.set("n", "yss", "ys_", { remap = true, desc = "Add surrounding to line" })
end)

-- <M-h/j/k/l> 로 현재 줄이나 선택 영역 옮기기
later(function()
  require("mini.move").setup()
end)
