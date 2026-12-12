# Neovim 설정

Neovim 0.13 기준. 플러그인 **설치·업데이트는 내장 `vim.pack`**, **지연 로딩은 [lz.n](https://github.com/lumen-oss/lz.n)** 이 담당한다.

## lazy.nvim 에서 바뀐 점

| | 이전 (lazy.nvim) | 현재 (vim.pack + lz.n) |
|---|---|---|
| 설치·업데이트 | `:Lazy` UI | `:packupdate` (내장) |
| 지연 로딩 | lazy.nvim 스펙 | lz.n 스펙 (필드가 거의 같음) |
| 잠금 파일 | `lazy-lock.json` | `nvim-pack-lock.json` |
| 설치 위치 | `~/.local/share/nvim/lazy/` | `~/.local/share/nvim/site/pack/core/opt/` |
| 시작 시간 (headless) | 약 60ms | 약 65ms |

참고로 lz.n 없이 전부 즉시 로드하면 약 146ms 였다.

그 밖에 달라진 점:

- snacks 대시보드의 `startup` 섹션 제거 (lazy.nvim 통계에 의존)
- blink.cmp 는 `cargo build` 대신 릴리스 태그의 미리 빌드된 바이너리 사용
- 기본 런타임 플러그인 비활성화는 `init.lua` 의 `vim.g.loaded_*` 로 처리

## 구조

```
init.lua                 옵션 → 플러그인 → 키맵 순으로 로드
lua/configs/pack.lua     플러그인 로더 (스펙 수집 → vim.pack 설치 → lz.n 로드)
lua/plugins/*.lua        플러그인 스펙. 파일 하나에 플러그인 하나 (여러 개면 리스트)
lua/plugins/libs.lua     다른 플러그인이 쓰는 라이브러리 (plenary, nui 등)
nvim-pack-lock.json      설치된 리비전 잠금 파일 (커밋 대상)
```

로더(`lua/configs/pack.lua`)가 하는 일:

1. `lua/plugins/*.lua` 의 스펙을 모두 모은다.
2. `PackChanged` 자동명령으로 빌드 훅을 건다. 새 머신에선 첫 `vim.pack.add` **도중에** lockfile 의 플러그인이 설치되므로 그보다 먼저 등록해야 한다.
3. lz.n 을 설치·로드하고, 나머지는 `vim.pack.add(..., { load = function() end })` 로 **설치만** 한다.
4. `require("lz.n").load(specs)` 가 트리거(키·명령·파일 타입·이벤트)에 맞춰 로드한다.

## 플러그인 스펙

lz.n 스펙에 설치용 필드 몇 개를 더한 형식이다. **파일은 테이블만 반환**해야 한다. 최상위에서 `vim.pack` 을 호출하거나 플러그인 모듈을 `require` 하면 안 된다 (수집 시점엔 아직 로드 전).

| 필드 | 설명 |
|---|---|
| `[1]` | 이름. 설치 디렉터리 이름이자 lz.n 이 `packadd` 하는 이름 (예: `"trouble.nvim"`) |
| `src` | 저장소 URL (예: `"https://github.com/folke/trouble.nvim"`) |
| `version` | 브랜치·태그·커밋 문자열, 또는 `vim.version.range("*")` |
| `build` | `function(path)` — 설치·업데이트 직후 실행 |
| 그 외 | lz.n 필드 그대로: `cmd`, `keys`, `ft`, `event`, `lazy`, `priority`, `before`, `after`, `beforeAll` |

### 지연 로딩 (기본)

```lua
-- lua/plugins/trouble.lua
return {
  "trouble.nvim",
  src = "https://github.com/folke/trouble.nvim",
  cmd = "Trouble",
  keys = {
    { "<leader>lx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics" },
  },
  after = function()
    require("trouble").setup({})
  end,
}
```

트리거는 `cmd`, `keys`, `ft`, `event`. lazy.nvim 의 `VeryLazy` 는 `event = "DeferredUIEnter"`.

### 시작 시 바로 로드

```lua
return {
  "oil.nvim",
  src = "https://github.com/stevearc/oil.nvim",
  lazy = false,
  priority = 1000, -- 선택. 클수록 먼저 (기본 50)
  keys = { { "-", "<CMD>Oil<CR>", desc = "Open parent directory" } }, -- eager 여도 keys 사용 가능
  after = function()
    require("oil").setup({})
  end,
}
```

### 의존성

lz.n 에는 `dependencies` 가 없다.

- **라이브러리** (plenary, nui 등): `lua/plugins/libs.lua` 에 `lazy = false` 로 추가해 시작할 때 rtp 에 올려둔다.
- **다른 플러그인이 먼저 로드돼야 할 때**: `before` 에서 `require("lz.n").trigger_load("noice.nvim")` (예: `lualine.lua`).
- lazy.nvim 과 달리 **`require` 만으로는 플러그인이 자동 로드되지 않는다.** 콜백 안에서 다른 플러그인을 쓸 땐 먼저 `trigger_load` (예: `oil.lua` 의 grug-far, `lspconfig.lua` 의 navic).

### 버전 · 빌드 훅

```lua
return {
  "nvim-treesitter",
  src = "https://github.com/nvim-treesitter/nvim-treesitter",
  version = "main",                    -- 브랜치
  build = function() vim.cmd("TSUpdate") end,
  ...
}

return {
  "blink.cmp",
  src = "https://github.com/saghen/blink.cmp",
  version = vim.version.range("*"),    -- 최신 릴리스 태그
  ...
}

return {
  "tree-sitter-ghostty",
  src = "https://github.com/bezhermoso/tree-sitter-ghostty",
  build = function(path) vim.system({ "make", "nvim_install" }, { cwd = path }) end,
  ...
}
```

## vim.pack 기본 사용법

### 플러그인 추가

`lua/plugins/<이름>.lua` 를 만들고 `:restart`. 새 플러그인은 확인 프롬프트 후 병렬로 설치된다.

### 업데이트

```vim
:packupdate              " 전체 업데이트 확인 (새 탭에 변경 내역 표시)
:packupdate fff.nvim     " 특정 플러그인만
:packupdate!             " 확인 없이 바로 적용
```

변경 내역 버퍼에서:

- `:write` → 업데이트 적용
- `:quit` → 취소
- `]]` / `[[` 로 플러그인 사이 이동, `gO` 로 목록 보기

적용한 뒤 `:restart` 로 새 코드를 불러오고, 바뀐 `nvim-pack-lock.json` 을 커밋한다.

### 설치된 플러그인 보기

```vim
:packupdate ++offline    " 다운로드 없이 현재 상태만 보기 (확인 후 :quit)
:checkhealth vim.pack    " 설치 상태 점검
```

```vim
" 업데이트가 있는지 확인 (rev 와 rev_to 가 다르면 업데이트 있음)
:lua vim.print(vim.pack.get(nil, { offline = false }))
```

### 플러그인 삭제

1. `lua/plugins/<이름>.lua` 파일 삭제
2. `:restart`
3. `:packdel ++all` — 설정에 없는(비활성) 플러그인을 디스크와 lockfile 에서 삭제 (특정 플러그인만: `:packdel <이름>`)

lockfile 에 남아 있으면 새 머신에서 다시 설치되므로 3번까지 해야 한다.

### 버전 고정 / 해제

- **고정**: `nvim-pack-lock.json` 에서 해당 플러그인의 `rev` 값을 스펙의 `version` 에 넣고 `:restart`.
- **해제**: `version` 을 원래 값(브랜치·`vim.version.range(...)`)으로 되돌리고 `:restart`.

### 업데이트 되돌리기

```bash
jj restore --from @- nvim/nvim-pack-lock.json   # 잠금 파일을 이전 커밋 상태로
```

그다음 nvim 에서:

```vim
:restart
:packupdate ++offline ++lockfile    " 잠금 파일 리비전으로 되돌림 (확인 후 :write)
```

### 다른 머신과 동기화

1. 저장소를 pull 하고 nvim 실행 → 잠금 파일에 있는 플러그인이 그 리비전으로 한 번에 설치된다.
2. 이미 설치된 플러그인을 잠금 파일에 맞추려면 `:packupdate ++lockfile` 후 `:write`.
3. 설정에서 빠진 플러그인은 `:packdel ++all` 로 정리.

### 주의

- 저장소 주소(`src`)만 바꾸면 이미 설치된 플러그인은 다시 받지 않는다 (0.13 `vim.pack.add` 는 src 를 비교하지 않음). `:packupdate <이름>` 을 하거나 `:packdel! <이름>` 후 `:restart`.

## lazy.nvim 스펙 대응표

| lazy.nvim | 여기서는 |
|---|---|
| `"owner/repo"` | `"repo"` + `src = "https://github.com/owner/repo"` |
| `opts = {...}` / `config = function() end` | `after = function() require("x").setup({...}) end` |
| `init = function() end` | `beforeAll = function() end` |
| `event = "VeryLazy"` | `event = "DeferredUIEnter"` |
| `event = "BufRead Cargo.toml"` | `event = { event = "BufRead", pattern = "Cargo.toml" }` |
| `name = "x"` | `[1]` 에 그대로 |
| `cmd`, `ft`, `keys`, `priority`, `lazy`, `enabled` | 그대로 |
| `dependencies` | `libs.lua` 또는 `before` 에서 `trigger_load` |
| `version = "*"` | `version = vim.version.range("*")` |
| `branch = "main"` | `version = "main"` |
| `build = ...` | `build = function(path) ... end` |
