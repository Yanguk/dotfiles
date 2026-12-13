---@diagnostic disable: undefined-global

return {
  "snacks.nvim",
  src = "https://github.com/folke/snacks.nvim",
  lazy = false,
  priority = 1000,
  keys = {
    -- lazygit
    {
      "<leader>lg",
      function()
        Snacks.lazygit()
      end,
      desc = "Lazygit",
    },
    -- picker
    {
      "<leader>fr",
      function()
        Snacks.picker.recent()
      end,
      desc = "Recent",
    },
    {
      "<leader>dv",
      function()
        Snacks.picker.git_log_file()
      end,
      desc = "Git Log (current file)",
    },
    {
      "<leader>gs",
      function()
        Snacks.picker.git_status()
      end,
      desc = "Git Status",
    },
    {
      "<leader>fb",
      function()
        Snacks.picker.buffers()
      end,
      desc = "Buffers",
    },
    -- buffer
    {
      "<leader>x",
      function()
        Snacks.bufdelete()
      end,
      desc = "Delete Buffer",
    },
    {
      "<leader>X",
      function()
        Snacks.bufdelete.other()
      end,
      desc = "Delete other buffers",
    },
    -- term
    {
      [[<c-\>]],
      function()
        Snacks.terminal()
      end,
      desc = "Toggle Terminal",
      mode = { "t", "n" },
    },
    {
      "<c-x>",
      [[<C-\><C-n>]],
      mode = { "t" },
      desc = "exit Terminal",
    },
    -- zen
    {
      "<leader>z",
      function()
        Snacks.zen()
      end,
      desc = "Toggle Zen Mode",
    },
    {
      "<leader>Z",
      function()
        Snacks.zen.zoom()
      end,
      desc = "Toggle Zoom",
    },
  },
  after = function()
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
      lazygit = {
        enabled = true,
        config = {
          os = {
            edit = '[ -z ""$NVIM"" ] && (nvim -- {{filename}}) || (nvim --server ""$NVIM"" --remote-send ""q"" && nvim --server ""$NVIM"" --remote {{filename}})',
          },
        },
      },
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
      -- words = { enabled = true },
      styles = {
        input = {
          relative = "cursor",
          row = -3,
        },
      },
    }

    require("snacks").setup(opts)
  end,
}
