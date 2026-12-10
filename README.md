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

