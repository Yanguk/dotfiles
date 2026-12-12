---@diagnostic disable: undefined-global

-- 설정에서 빠진 플러그인 삭제 (:packdel ++all). 지울 게 없으면 E5809 대신 알림만 띄운다
local function pack_clean()
  local ok, err = pcall(vim.cmd, "packdel ++all")

  if not ok then
    vim.notify((tostring(err):match("E5809: .*") or tostring(err)), vim.log.levels.INFO)
  end
end

-- lazy.nvim 의 Sync 처럼: 정리 후 업데이트 (설치는 시작할 때 자동으로 됨)
local function pack_sync()
  pack_clean()
  vim.cmd("packupdate")
end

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
            { icon = "󰃢 ", key = "C", desc = "Pack Clean", action = pack_clean },
            { icon = "󰓦 ", key = "S", desc = "Pack Sync", action = pack_sync },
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
