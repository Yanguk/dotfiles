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


