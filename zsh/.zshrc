# eval "$(zellij setup --generate-auto-start zsh)"
ZVM_SYSTEM_CLIPBOARD_ENABLED=true

# # 1. Fastest prompts and lightweight sources early
(( ${+commands[direnv]} )) && emulate zsh -c "$(direnv export zsh)"

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

(( ${+commands[direnv]} )) && emulate zsh -c "$(direnv hook zsh)"

# 2. Essential env and PATH first
export LANG=en_US.UTF-8
export XDG_CONFIG_HOME="$HOME/.config"
export GPG_TTY=$TTY
export EDITOR=nvim

HISTSIZE=10000
SAVEHIST=10000

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# 3. Plugins (antidote) - static bundle, manual update only!
zsh_plugins=${ZDOTDIR}/.zsh_plugins

# Ensure the .zsh_plugins.txt file exists so you can add plugins.
[[ -f ${zsh_plugins}.txt ]] || touch ${zsh_plugins}.txt

# Generate a new static file whenever .zsh_plugins.txt is updated.
if [[ ! ${zsh_plugins}.zsh -nt ${zsh_plugins}.txt ]]; then
    # Lazy-load at nix config.promptInit
    antidote bundle <${zsh_plugins}.txt >|${zsh_plugins}.zsh
fi

# oh-my-zsh 플러그인(jj 등)이 completion 캐시 경로로 사용
export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d $ZSH_CACHE_DIR/completions ]] || mkdir -p "$ZSH_CACHE_DIR/completions"

# Source your static plugins file.
source ${zsh_plugins}.zsh

setopt HIST_IGNORE_SPACE

# 4. Aliases/functions (after essentials)
alias lg="lazygit"
alias ld="lazydocker"
alias ju="jjui"
alias vi="nvim"
alias tzU="sudo ln -sf /usr/share/zoneinfo/UTC /etc/localtime"
alias tzR="sudo ln -sf /usr/share/zoneinfo/Asia/Seoul /etc/localtime"
alias awspf='export AWS_PROFILE=$(sed -n -E "s/\[(profile )?([^][]+)\]?\s*$/\2/p" ~/.aws/credentials ~/.aws/config | sort -rg | uniq | fzf)'
alias nixUpdate="sudo nix flake update --flake ~/.config/nix"
alias nixSwitch="sudo darwin-rebuild switch --flake ~/.config/nix#yanguk"
# alias nixUpgrade="sudo determinate-nixd upgrade"
alias nixClean="nix-collect-garbage -d"

alias python3="uv run python3"

alias pss="pnpm run \$(cat package.json | jq -r '.scripts | keys[]' | fzf)"
alias nss="npm run \$(cat package.json | jq -r '.scripts | keys[]' | fzf)"
alias yss="yarn run \$(cat package.json | jq -r '.scripts | keys[]' | fzf)"
alias bss="bun run \$(cat package.json | jq -r '.scripts | keys[]' | fzf)"

alias pandoc='pandoc --defaults ~/.config/pandoc/defaults.yaml'
alias switchTheme='osascript -e '\''tell application "System Events" to tell appearance preferences to set dark mode to not dark mode'\'''
alias jrnl=" jrnl"

function gccr() {
    local out="a_$(date +%s)"
    gcc -Wall -Wextra "$@" -o "$out" && ./"$out"
    rm -f "$out"
}


function yz() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

function zvm_before_init() {
    # up, down 시 히스토리 substring search
    autoload -U history-search-end
    zle -N history-beginning-search-backward-end history-search-end
    zle -N history-beginning-search-forward-end history-search-end
    # bindkey "^[[A" history-beginning-search-backward-end
    # bindkey "^[[B" history-beginning-search-forward-end

    # zsh-vi-mode
    zvm_bindkey viins '^[[A' history-beginning-search-backward-end
    zvm_bindkey viins '^[[B' history-beginning-search-forward-end
    zvm_bindkey vicmd '^[[A' history-beginning-search-backward-end
    zvm_bindkey vicmd '^[[B' history-beginning-search-forward-end
}

# To customize prompt, run `p10k configure` or edit ~/.config/zsh/.p10k.zsh.
# [[ ! -f ~/.config/zsh/.p10k.zsh ]] || source ~/.config/zsh/.p10k.zsh

[[ ! -f ~/.config/zsh/.p10k.jujutsu.zsh ]] || source ~/.config/zsh/.p10k.jujutsu.zsh

export NODE_EXTRA_CA_CERTS="$HOME/.certs/daekyo-ca.pem"
export PATH=/opt/homebrew/share/google-cloud-sdk/bin:"$PATH"

# mise: node 등 런타임 버전 관리 (프롬프트마다 PATH 맨 앞에 mise 경로를 넣는다)
(( ${+commands[mise]} )) && eval "$(mise activate zsh)"

# alacritty
if [[ "$ALACRITTY" == "true" ]]; then
    ALA_HOME="$HOME/.config/alacritty/themes"

    if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == "Dark" ]]; then
        ln -sf "$ALA_HOME/themes/catppuccin_mocha.toml" "$ALA_HOME/active.toml"
    else
        ln -sf "$ALA_HOME/themes/catppuccin_latte.toml" "$ALA_HOME/active.toml"
    fi
fi

# ghgrab: OS 다크/라이트 모드에 맞춰 catppuccin 테마 적용
# macOS에서 ghgrab은 ~/Library/Application Support/ghgrab/theme.toml 을 읽는다
ghgrab() {
    local flavor=latte
    if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == "Dark" ]]; then
        flavor=mocha
    fi
    ln -sf "$HOME/.config/ghgrab/catppuccin-$flavor.toml" \
        "$HOME/Library/Application Support/ghgrab/theme.toml"
    command ghgrab "$@"
}

# jrnl을 TODO처럼 쓰기
#   todo add 내용   @todo [ ] 항목 추가
#   todo            미완료·보류 목록 (제목만)
#   todo ls         미완료·보류 목록 (본문 포함)
#   todo done N     N번째 항목 → [x] 완료
#   todo hold N     N번째 항목 → [-] 보류
#   todo unhold N   N번째 보류 항목 → [ ] 미완료
# 순번 N은 @todo 항목 중 [x]를 뺀 [ ]·[-] 항목을 시간순으로 센 값
function todo() {
    local listed='\[[ -]\]'   # 목록에 보이는 상태: [ ] 미완료, [-] 보류
    local from to

    case $1 in
        add)
            shift
            jrnl "@todo [ ] $*"
            return
            ;;
        "")
            jrnl @todo --format short 2>/dev/null | grep -v '\[x\]' | cat -n
            return
            ;;
        ls)
            # 번호는 헤더(날짜로 시작하는 줄)에만 붙여 done/hold 순번과 맞춘다
            jrnl @todo 2>/dev/null | awk '
                { plain = $0; gsub(/\033\[[0-9;]*m/, "", plain) }   # 색 코드 뺀 텍스트로 판별
                plain ~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] / {
                    skip = (plain ~ /\[x\]/)                         # 완료 항목은 본문까지 건너뜀
                    if (!skip) printf "%6d\t%s\n", ++n, $0
                    next
                }
                !skip && plain != "" { printf "      \t%s\n", $0 }
            '
            return
            ;;
        done) from=$listed;  to='[x]' ;;
        hold)   from='\[ \]';  to='[-]' ;;
        unhold) from='\[-\]';  to='[ ]' ;;
        *)      echo "usage: todo [add 내용 | ls | done N | hold N | unhold N]" >&2; return 1 ;;
    esac

    # @todo 항목을 --edit으로 열고, 에디터 대신 perl이 목록 N번째 항목의 상태만 바꾼다
    jrnl @todo --edit --config-override editor \
        "perl -i -pe 's/$from/$to/ if /$listed/ && ++\$c == $2'" 2>/dev/null
}

## office
# MacMOffice 경로
export MOFFICE="/Users/Shared/.JNESS/Apps/MacMOffice.app/Contents/MacOS/MacMOffice"

moffice() {
    case "$1" in
        run)
            nohup "$MOFFICE" >/dev/null 2>&1 &
            echo "MacMOffice started in background (PID: $!)"
            ;;
        kill)
            pkill -f "$MOFFICE"
            echo "MacMOffice stopped"
            ;;
        status)
            pgrep -af "$MOFFICE" || echo "MacMOffice is not running"
            ;;
        *)
            echo "Usage: moffice {run|kill|status}"
            ;;
    esac
}

# lighter VM에 대교 CA를 넣는다 (lighter upgrade 후 x509 에러가 다시 나면 실행)
#   lighter-trust-ca [pem 경로]   기본값: ~/.config/nix/certs/daekyo-ca.pem
# --privileged --pid=host : 컨테이너가 VM 자체의 프로세스를 볼 수 있게 함
# nsenter -t 1 -m         : VM의 init(PID 1) 파일시스템으로 들어가 VM 쪽 파일을 고침
# update-ca-certificates  : VM 시스템 CA 번들을 다시 만든다 (dockerd는 재시작해야 반영)
function lighter-trust-ca() {
    local pem="${1:-$HOME/.config/nix/certs/daekyo-ca.pem}"
    docker --context lighter run --rm -i --privileged --pid=host alpine \
        nsenter -t 1 -m -- sh -c 'cat > /usr/local/share/ca-certificates/daekyo-ssl.crt && update-ca-certificates' \
        < "$pem" && lighter restart
}

# 개인 AI 스킬(~/.config/agents/skills)을 Claude Code·Codex 스킬 디렉터리에 링크
[[ -x ~/.config/agents/sync-skills.sh ]] && ~/.config/agents/sync-skills.sh
