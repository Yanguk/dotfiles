# vim.pack 사용법

플러그인은 Neovim 내장 `vim.pack` 으로 설치·업데이트한다. 설치 위치는 `~/.local/share/nvim/site/pack/core/opt/`, 잠금 파일은 `nvim-pack-lock.json`.

## 플러그인 추가

`plugin/<이름>.lua` 를 만들고 `:restart`. 새 플러그인은 확인 프롬프트 후 설치된다.

`plugin/*.lua` 는 시작할 때 Neovim 이 파일명 순으로 자동 실행한다(`require` 불필요). 먼저 로드할 파일은 `00-`, `01-` 을 붙인다.

로드 시점은 파일 안에서 정한다:

| 시점 | 방법 |
| --- | --- |
| 시작할 때 | `vim.pack.add` 후 바로 `setup` |
| 시작 직후 | `vim.schedule` 안에서 `vim.pack.add` 와 `setup` |
| 명령을 처음 쓸 때 | `CmdUndefined` autocmd 에서 `packadd` 와 `setup` |
| 이벤트·파일타입 | `InsertEnter`, `FileType` 등의 autocmd 에서 `packadd` 와 `setup` |

autocmd 로 미룰 때도 `vim.pack.add(..., { load = function() end })` 는 파일 맨 위에서 호출한다. 그러지 않으면 아직 로드되지 않은 플러그인이 비활성으로 잡혀 `:packdel ++all` 에 지워진다.

빌드가 필요하면 `PackChanged` autocmd 로 업데이트를 처리하고, 첫 설치는 결과물이 있는지로 판단한다(`plugin/fff.lua` 참고).

## 업데이트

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

## 설치된 플러그인 보기

```vim
:packupdate ++offline    " 다운로드 없이 현재 상태만 보기 (확인 후 :quit)
:checkhealth vim.pack    " 설치 상태 점검
```

```vim
" 업데이트가 있는지 확인 (rev 와 rev_to 가 다르면 업데이트 있음)
:lua vim.print(vim.pack.get(nil, { offline = false }))
```

## 플러그인 삭제

1. `plugin/<이름>.lua` 파일 삭제
2. `:restart`
3. `:packdel ++all` — 설정에 없는(비활성) 플러그인을 디스크와 lockfile 에서 삭제 (특정 플러그인만: `:packdel <이름>`)

lockfile 에 남아 있으면 새 머신에서 다시 설치되므로 3번까지 해야 한다.

## 버전 고정 / 해제

- **고정**: `nvim-pack-lock.json` 에서 해당 플러그인의 `rev` 값을 스펙의 `version` 에 넣고 `:restart`.
- **해제**: `version` 을 원래 값(브랜치·`vim.version.range(...)`)으로 되돌리고 `:restart`.

## 업데이트 되돌리기

```bash
jj restore --from @- nvim/nvim-pack-lock.json   # 잠금 파일을 이전 커밋 상태로
```

그다음 nvim 에서:

```vim
:restart
:packupdate ++offline ++lockfile    " 잠금 파일 리비전으로 되돌림 (확인 후 :write)
```

## 다른 머신과 동기화

1. 저장소를 pull 하고 nvim 실행 → 잠금 파일에 있는 플러그인이 그 리비전으로 한 번에 설치된다.
2. 이미 설치된 플러그인을 잠금 파일에 맞추려면 `:packupdate ++lockfile` 후 `:write`.
3. 설정에서 빠진 플러그인은 `:packdel ++all` 로 정리.

## 주의

- 저장소 주소(`src`)만 바꾸면 이미 설치된 플러그인은 다시 받지 않는다 (0.13 `vim.pack.add` 는 src 를 비교하지 않음). `:packupdate <이름>` 을 하거나 `:packdel! <이름>` 후 `:restart`.
