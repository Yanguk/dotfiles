#!/bin/sh
# ~/.config/agents/skills/* 를 각 에이전트 스킬 디렉터리에 심볼릭 링크로 연결한다
#   Claude Code: ~/.claude/skills, Codex 등: ~/.agents/skills
src="$HOME/.config/agents/skills"

for dest in "$HOME/.claude/skills" "$HOME/.agents/skills"; do
  mkdir -p "$dest"

  # 삭제된 내 스킬을 가리키는 깨진 링크 정리 (다른 출처 링크는 건드리지 않음)
  for l in "$dest"/*; do
    if [ -L "$l" ] && [ ! -e "$l" ]; then
      case "$(readlink "$l")" in
        "$src"/*) rm "$l" ;;
      esac
    fi
  done

  for s in "$src"/*/; do
    [ -f "$s/SKILL.md" ] || continue
    target="$dest/$(basename "$s")"
    # 같은 이름의 실제 디렉터리가 있으면 덮어쓰지 않고 경고만
    if [ -e "$target" ] && [ ! -L "$target" ]; then
      echo "sync-skills: $target 가 이미 존재해 건너뜀" >&2
      continue
    fi
    ln -sfn "${s%/}" "$target"
  done
done
