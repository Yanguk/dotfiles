-- 파일을 열면 treesitter 를 켠다. 파서가 없으면 설치한 뒤 켠다
local M = {}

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

  -- 폴딩: treesitter (그 외 버퍼는 10_options.lua 의 indent 폴딩)
  for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
    vim.wo[win][0].foldmethod = "expr"
    vim.wo[win][0].foldexpr = vim.treesitter.foldexpr
  end
end

function M.start(bufnr, filetype)
  if filetype == "" or vim.bo[bufnr].buftype ~= "" then
    return
  end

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

  installing_languages[lang] = true

  treesitter.install({ lang }, { summary = true }):await(function(err, ok)
    installing_languages[lang] = nil

    if err or not ok then
      vim.schedule(function()
        vim.notify(string.format("Failed to install treesitter parser '%s'", lang), vim.log.levels.ERROR)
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

return M
