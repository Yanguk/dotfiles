# install lix

[lix](https://lix.systems/install/#on-any-other-linuxmacos-system)

## nix-darwin install & switch

[nix-darwin](https://github.com/nix-darwin/nix-darwin)

- install

```bash
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ~/.config/nix#yanguk
```

- switch

```bash
sudo darwin-rebuild switch --flake ~/.config/nix#yanguk
```

# mise

런타임(node, bun, pnpm, uv)과 nvim 용 LSP 서버·포매터를 `mise/config.toml`에서 관리한다. mise 자체는 nix-darwin(homebrew brews)으로 설치되고, `zsh/.zshrc`의 `mise activate zsh`로 PATH 에 올라간다.

- 설치·업데이트

```bash
mise install    # config.toml 의 도구 설치
mise upgrade    # latest 로 지정된 도구 최신화
```

- LSP 서버나 포매터를 추가할 때는 `mise/config.toml`에 넣고 `nvim/lua/plugins/lspconfig.lua`(또는 `conform.lua`)에 등록한다.
- mise 에 없는 것: `nil`, `nixfmt`는 nix(`nix/configuration.nix`), `clangd`는 Xcode.

# keyboard layout

[gurem](https://github.com/gureum/gureum)

- Add `Han 3set Shin P2`

[canary](https://github.com/Apsu/Canary/blob/main/INSTALL.md)

# 에이전트 전역 지침

```bash
echo '@~/.config/agents/AGENT.md' > ~/.codex/AGENTS.md
echo '@~/.config/agents/AGENT.md' > ~/.claude/CLAUDE.md


# or
ln -sf ~/.config/agents/AGENT.md ~/.codex/AGENTS.md
ln -sf ~/.config/agents/AGENT.md ~/.claude/CLAUDE.md
```

# 에이전트 스킬

직접 작성한 스킬만 `agents/skills/`에서 관리한다. 외부 스킬은 `npx skills add -g`로 `~/.agents/skills`에 따로 설치한다.

```text
agents/
├── AGENT.md
└── skills/
    └── <name>/
        └── SKILL.md
```

