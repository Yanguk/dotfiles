-- helper function to parse output
local function parse_output(proc)
  local result = proc:wait()
  local ret = {}
  if result.code == 0 then
    for line in vim.gsplit(result.stdout, "\n", { plain = true, trimempty = true }) do
      -- Remove trailing slash
      line = line:gsub("/$", "")
      ret[line] = true
    end
  end
  return ret
end

-- build git status cache
local function new_git_status()
  return setmetatable({}, {
    __index = function(self, key)
      local ignore_proc = vim.system(
        { "git", "ls-files", "--ignored", "--exclude-standard", "--others", "--directory" },
        {
          cwd = key,
          text = true,
        }
      )
      local tracked_proc = vim.system({ "git", "ls-tree", "HEAD", "--name-only" }, {
        cwd = key,
        text = true,
      })
      local ret = {
        ignored = parse_output(ignore_proc),
        tracked = parse_output(tracked_proc),
      }

      rawset(self, key, ret)
      return ret
    end,
  })
end

local git_status = new_git_status()

local detail = false

vim.pack.add({ "https://github.com/stevearc/oil.nvim" }, { load = function() end })

local group = vim.api.nvim_create_augroup("user_oil_load", { clear = true })

local function load()
  vim.api.nvim_clear_autocmds({ group = group }) -- 한 번만 로드
  vim.cmd.packadd("oil.nvim")

  -- Clear git status cache on refresh
  local refresh = require("oil.actions").refresh
  local orig_refresh = refresh.callback
  refresh.callback = function(...)
    git_status = new_git_status()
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
      is_hidden_file = function(name, bufnr)
        local dir = require("oil").get_current_dir(bufnr)
        local is_dotfile = vim.startswith(name, ".") and name ~= ".."
        -- if no local directory (e.g. for ssh connections), just hide dotfiles
        if not dir then
          return is_dotfile
        end
        -- dotfiles are considered hidden unless tracked
        if is_dotfile then
          return not git_status[dir].tracked[name]
        else
          -- Check if file is gitignored
          return git_status[dir].ignored[name]
        end
      end,
    },
    -- delete_to_trash = true,
    lsp_file_methods = {
      autosave_changes = "unmodified",
    },
  }

  require("oil").setup(opts)
end

-- `nvim <디렉터리>` 일 때만 바로 로드. 그 외엔 :Oil 이나 디렉터리 버퍼에 들어갈 때 로드
if vim.fn.isdirectory(vim.fn.argv(0, -1)) == 1 then
  load()
else
  vim.api.nvim_create_autocmd("CmdUndefined", { group = group, pattern = "Oil", callback = load })
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function(args)
      if vim.fn.isdirectory(args.file) == 1 then
        load() -- setup 이 현재 디렉터리 버퍼를 oil 로 연다. 이후엔 oil 이 직접 처리
      end
    end,
  })
end

vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
