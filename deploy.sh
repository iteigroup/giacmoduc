#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
site=/etc/nginx/sites-enabled/zz-gokorea39
root=/var/www/gokorea39
domain=gokorea39.eigroup.io
systemctl is-active --quiet nginx
command -v curl >/dev/null
config=$(nginx -T)
check() {
    curl --noproxy '*' -fsS --max-time 5 -H "Host: $domain" "http://127.0.0.1/$1" | cmp - "$2"
}
archive=
loaded=no
previous=/etc/nginx/sites-enabled/zz-giacmoduc65
if [[ -L "$site" || -L "$root" ]]; then
    echo 'Dừng vì đường dẫn là liên kết tượng trưng.'
    exit 1
fi
if [[ -f "$site" ]] && cmp -s "$site" gokorea39.conf; then
    check '' index.html
    check students.png students.png
    check korea39.png korea39.png
    echo "OK http://$domain/"
    exit 0
fi
if [[ "${config,,}" == *"$domain"* ]]; then
    echo 'Tên miền đã có cấu hình riêng. Dừng để tránh ghi đè.'
    exit 1
fi
if [[ -e "$site" || -e "$root" ]]; then
    echo 'Đã có cấu hình hoặc thư mục GO KOREA. Dừng để tránh ghi đè.'
    exit 1
fi
if [[ -e "$previous" ]]; then
    grep -Fq 'server_name giacmoduc65.eigroup.io;' "$previous"
    if grep -E '^[[:space:]]*server_name[[:space:]]' "$previous" | grep -Fv 'server_name giacmoduc65.eigroup.io;'; then
        echo 'Cấu hình dùng chung tên miền. Dừng để kiểm tra.'
        exit 1
    fi
    archive=$(mktemp -d /etc/nginx/retired-gmd65.XXXXXX)
fi
mkdir -m 755 "$root"
rollback() {
    if [[ -n "${archive:-}" && -e "$archive/site" ]]; then
        mv "$archive/site" "$previous"
    fi
    unlink "$site" || true
    unlink "$root/index.html" || true
    unlink "$root/students.png" || true
    unlink "$root/korea39.png" || true
    rmdir "$root"
    if [[ "${loaded:-}" == yes ]]; then systemctl reload nginx; fi
}
trap rollback EXIT
install -m 644 index.html students.png korea39.png "$root/"
if [[ -n "${archive:-}" ]]; then mv "$previous" "$archive/site"; fi
install -m 644 gokorea39.conf "$site"
nginx -t
loaded=yes
systemctl reload nginx
sleep 1
check '' index.html
check students.png students.png
check korea39.png korea39.png
trap - EXIT
echo "OK http://$domain/"
