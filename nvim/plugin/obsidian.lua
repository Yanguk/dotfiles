-- use latest release, remove version to use latest commit

vim.pack.add(
  { { src = "https://github.com/obsidian-nvim/obsidian.nvim", version = vim.version.range("*") } },
  { load = function() end }
)

local group = vim.api.nvim_create_augroup("user_obsidian_load", { clear = true })

local function load()
  vim.api.nvim_clear_autocmds({ group = group }) -- 한 번만 로드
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

vim.api.nvim_create_autocmd("CmdUndefined", { group = group, pattern = "Obsidian", callback = load })
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "markdown",
  callback = function(args)
    load()
    -- 지금 처리 중인 FileType 은 방금 등록된 autocmd 에 전달되지 않으므로 첫 버퍼에 다시 실행
    vim.api.nvim_exec_autocmds("FileType", { group = "obsidian_setup", buf = args.buf, modeline = false })
  end,
})
