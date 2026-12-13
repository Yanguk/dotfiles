
local installing_languages = {}

-- 처음 쓸 때 require (사용 가능한 언어 목록 계산 비용을 뒤로 미룸)
local available_languages = nil

local function get_available_languages()
  if not available_languages then
    available_languages = {}

    for _, lang in ipairs(require("nvim-treesitter").get_available()) do
      available_languages[lang] = true
    end
  end

  return available_languages
end

local function enable_treesitter(bufnr, lang)
  if not pcall(vim.treesitter.start, bufnr, lang) then
    return
  end

  -- 0.13: expr 옵션에 Lua 함수를 직접 지정 가능
  vim.bo[bufnr].indentexpr = function()
    return require("nvim-treesitter").indentexpr()
  end

  -- 폴딩: treesitter (그 외 버퍼는 options.lua 의 indent 폴딩)
  for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
    vim.wo[win][0].foldmethod = "expr"
    vim.wo[win][0].foldexpr = vim.treesitter.foldexpr
  end
end

local function install_parser(bufnr, filetype, opts)
  if filetype == "" or vim.bo[bufnr].buftype ~= "" then
    return
  end

  opts = opts or {}

  local lang = vim.treesitter.language.get_lang(filetype) or filetype
  if not get_available_languages()[lang] then
    return
  end

  local treesitter = require("nvim-treesitter")
  local installed = treesitter.get_installed()

  if vim.tbl_contains(installed, lang) then
    enable_treesitter(bufnr, lang)
    return
  end

  if installing_languages[lang] then
    return
  end

  if opts.confirm ~= false then
    local choice = vim.fn.confirm(
      string.format("treesitter parser '%s' is not installed. Install it now?", lang),
      "&Yes\n&No",
      1
    )

    if choice ~= 1 then
      return
    end
  end

  installing_languages[lang] = true

  treesitter
    .install({ lang }, { summary = true })
    :await(function(err, ok)
      installing_languages[lang] = nil

      if err or not ok then
        vim.schedule(function()
          vim.notify(
            string.format("Failed to install treesitter parser '%s'", lang),
            vim.log.levels.ERROR
          )
        end)
        return
      end

      vim.schedule(function()
        vim.notify(string.format("Installed treesitter parser '%s'", lang), vim.log.levels.INFO)

        if vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].filetype == filetype then
          enable_treesitter(bufnr, lang)
        end
      end)
    end)
end

-- local function maybe_install_parser(bufnr, filetype)
--   install_parser(bufnr, filetype, { confirm = true })
-- end

local function auto_install_parser(bufnr, filetype)
  install_parser(bufnr, filetype, { confirm = false })
end

return {
  "nvim-treesitter",
  src = "https://github.com/nvim-treesitter/nvim-treesitter",
  version = "main",
  build = function()
    vim.cmd("TSUpdate")
  end,
  -- 첫 FileType 에 로드 (lz.n 이 로드 후 같은 이벤트를 다시 발생시켜 아래 autocmd 도 실행됨)
  event = "FileType",
  after = function()
    local group = vim.api.nvim_create_augroup("user_treesitter_install_prompt", { clear = true })

    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      callback = function(args)
        -- maybe_install_parser(args.buf, args.match)
        auto_install_parser(args.buf, args.match)
      end,
    })
  end,
}
