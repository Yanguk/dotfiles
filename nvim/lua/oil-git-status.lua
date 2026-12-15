-- oil.nvim: gitignore 된 파일과 추적하지 않는 dotfile 을 숨긴다
local M = {}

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

function M.reset()
  git_status = new_git_status()
end

function M.is_hidden_file(name, bufnr)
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
end

return M
