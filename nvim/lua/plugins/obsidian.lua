-- use latest release, remove version to use latest commit

return {
  "obsidian.nvim",
  src = "https://github.com/obsidian-nvim/obsidian.nvim",
  version = vim.version.range("*"),
  ft = "markdown",
  cmd = "Obsidian",
  after = function()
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
  end,
}
