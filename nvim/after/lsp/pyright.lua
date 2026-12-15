local pyright_python_paths = {} -- root_dir → uv python 경로 (없으면 false)

return {
  -- uv python find 를 비동기로 돌려 결과를 루트별로 캐시한 뒤 시작 (before_init 에서 동기 실행하면 UI 가 멈춤)
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, vim.lsp.config.pyright.root_markers)
    local key = root or ""

    if pyright_python_paths[key] then
      return on_dir(root)
    end

    local cwd = root or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
    local ok = pcall(vim.system, { "uv", "python", "find" }, { cwd = cwd, text = true }, function(result)
      pyright_python_paths[key] = result.code == 0 and vim.trim(result.stdout) or false
      vim.schedule(function()
        on_dir(root)
      end)
    end)

    -- uv 가 없으면 바로 시작
    if not ok then
      pyright_python_paths[key] = false
      on_dir(root)
    end
  end,
  before_init = function(_, config)
    local python_path = pyright_python_paths[config.root_dir or ""]

    if python_path and python_path ~= "" then
      config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
        python = { pythonPath = python_path },
      })
    end
  end,
  handlers = {
    ["$/progress"] = function() end,
  },
}
