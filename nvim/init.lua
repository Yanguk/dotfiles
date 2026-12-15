-- ┌───────────┐
-- │ nvim 설정 │
-- └───────────┘
--
-- 구조는 MiniMax(https://nvim-mini.org/MiniMax)를 따른다.
--
-- ├ init.lua          가장 먼저 실행. 공용 헬퍼(Config) 정의
-- ├ plugin/           시작할 때 파일명 순으로 자동 실행 (:h load-plugins)
-- ├── 10_options.lua  내장 옵션
-- ├── 20_keymaps.lua  키맵 (플러그인 키맵 포함)
-- ├── 30_mini.lua     mini.* 플러그인
-- ├── 40_plugins.lua  UI·편집·도구 플러그인
-- ├── 50_coding.lua   treesitter, LSP, 자동완성, 포맷, 언어별 플러그인
-- ├ after/
-- ├── ftplugin/       파일타입별 설정
-- ├── lsp/            LSP 서버별 설정 (nvim-lspconfig 기본값을 덮어씀)
-- ├ lua/              위 파일에서 require 하는 긴 코드

vim.loader.enable()

-- 사용하지 않는 기본 런타임 플러그인 비활성화
vim.g.loaded_nvim_dir_plugin = 1 -- 0.13 기본 디렉터리 브라우저 (oil.nvim 사용)
vim.g.loaded_gzip = 1
vim.g.loaded_matchit = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_remote_plugins = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_nvim_zip_plugin = 1

-- 파일끼리 값을 주고받는 전역 테이블
_G.Config = {}

-- Autocommand =================================================================

local group = vim.api.nvim_create_augroup("custom-config", {})

Config.new_autocmd = function(event, pattern, callback, desc)
  vim.api.nvim_create_autocmd(event, { group = group, pattern = pattern, callback = callback, desc = desc })
end

-- 플러그인 빌드 ===============================================================

-- lockfile 의 플러그인은 첫 vim.pack.add() 에서 한꺼번에 설치되므로, 훅은 반드시 그 전에 등록한다
Config.on_packchanged = function(name, kinds, callback, desc)
  Config.new_autocmd("PackChanged", "*", function(ev)
    if ev.data.spec.name ~= name or not vim.tbl_contains(kinds, ev.data.kind) then
      return
    end
    if not ev.data.active then
      vim.cmd.packadd(name)
    end

    -- 여기서 에러가 나면 나머지 플러그인 설치와 lockfile 기록까지 중단되므로 알리기만 한다
    local ok, err = pcall(callback, ev.data)
    if not ok then
      vim.notify(("%s 실패: %s\n%s"):format(desc, name, err), vim.log.levels.ERROR)
    end
  end, desc)
end

Config.on_packchanged("fff.nvim", { "install", "update" }, function()
  require("fff.download").download_or_build_binary()
end, "바이너리 다운로드")

Config.on_packchanged("nvim-treesitter", { "update" }, function()
  vim.cmd("TSUpdate")
end, "파서 업데이트")

-- 로컬 경로에서 설치하는 파서라 TSUpdate 가 변경을 감지하지 못하고, 파서가 없으면 플러그인의 ftplugin 이 에러를 낸다
-- 전체 설치 중에는 nvim-treesitter 가 아직 없을 수 있어 schedule 로 미룬다
Config.on_packchanged("tree-sitter-ghostty", { "install", "update" }, function()
  vim.schedule(function()
    require("nvim-treesitter").install({ "ghostty" }, { force = true })
  end)
end, "ghostty 파서 설치")

-- 로드 시점 ===================================================================

vim.pack.add({ { src = "https://github.com/nvim-mini/mini.misc", version = vim.version.range("*") } })

-- 각 블록은 에러가 나도 알림만 띄우고 나머지 설정은 계속 실행된다 (:h MiniMisc.safely())
-- - now:         바로 실행. 첫 화면에 필요한 것
-- - later:       시작 직후 하나씩 실행. 대부분은 이걸로 충분하다
-- - now_if_args: `nvim 파일` 로 열면 now, 아니면 later
-- - on_event:    이벤트가 처음 발생할 때. "이벤트1,이벤트2~패턴" 형식
--                명령을 처음 쓸 때 로드하려면 "CmdUndefined~명령"
local safely = require("mini.misc").safely

Config.now = function(f)
  safely("now", f)
end
Config.later = function(f)
  safely("later", f)
end
Config.now_if_args = vim.fn.argc(-1) > 0 and Config.now or Config.later
Config.on_event = function(event, f)
  safely("event:" .. event, f)
end

-- on_event 로 로드할 플러그인을 설치·등록만 한다 (로드는 packadd 로)
-- 등록하지 않으면 아직 안 쓴 플러그인이 비활성으로 잡혀 `:packdel ++all` 에 지워진다
Config.register = function(specs)
  vim.pack.add(specs, { load = function() end })
end
