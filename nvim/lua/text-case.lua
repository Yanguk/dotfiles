-- 커서 아래 단어의 표기법을 kebab-case → camelCase → snake_case → kebab-case 순으로 바꾼다
local M = {}

-- "fooBar", "foo-bar", "FOO_BAR" → { "foo", "bar" },  "HTTPServer" → { "http", "server" }
local function split_words(word)
  local spaced = word:gsub("([%l%d])(%u)", "%1 %2"):gsub("(%u)(%u%l)", "%1 %2"):gsub("[-_]", " ")

  return vim.split(spaced:lower(), " ", { trimempty = true })
end

local function to_camel(parts)
  local out = parts[1]

  for i = 2, #parts do
    out = out .. parts[i]:sub(1, 1):upper() .. parts[i]:sub(2)
  end

  return out
end

local function next_case(word)
  local parts = split_words(word)

  if #parts == 0 then -- "-", "__" 처럼 구분자만 있는 경우
    return word
  end

  if word:find("-", 1, true) then
    return to_camel(parts)
  end

  if word:find("_", 1, true) then
    return table.concat(parts, "-")
  end

  return table.concat(parts, "_")
end

M.cycle = function()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0)) -- col 은 0 부터
  local line = vim.api.nvim_get_current_line()

  -- 커서가 걸친 [영문자·숫자·-·_] 덩어리 (1 부터 세는 위치)
  local first = line:sub(1, col):find("[%w_-]*$")
  local _, last = line:find("^[%w_-]*", col + 1)
  local word = line:sub(first, last)

  if word == "" then
    vim.notify("No word under cursor", vim.log.levels.WARN)
    return
  end

  vim.api.nvim_buf_set_text(0, row - 1, first - 1, row - 1, last, { next_case(word) })
end

return M
