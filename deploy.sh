#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
site=/etc/nginx/sites-enabled/zz-giacmoduc65
root=/var/www/giacmoduc65
domain=giacmoduc65.eigroup.io
systemctl is-active --quiet nginx
command -v curl >/dev/null
config=$(nginx -T)
check() {
    curl --noproxy '*' -fsS --max-time 5 -H "Host: $domain" "http://127.0.0.1/$1" | cmp - "$2"
}
backup=
fresh=no
if [[ -L "$site" || -L "$root" ]]; then
    echo 'Dừng vì đường dẫn là liên kết tượng trưng.'
    exit 1
fi
if [[ -f "$site" ]] && cmp -s "$site" giacmoduc.conf; then
    check '' index.html
    check students.png students.png
    echo "OK http://$domain/"
    exit 0
fi
if [[ "${config,,}" == *"$domain"* ]]; then
    echo 'Tên miền đã có cấu hình riêng. Dừng để tránh ghi đè.'
    exit 1
fi
if [[ -e "$site" || -e "$root" ]]; then
    # Only migrate the known IP-based release, preserving local edits.
    echo "8548ed418f1685def52f24bb2f1cfbea37b7f81ccbad1a554387100517abe60d  $site" | sha256sum -c -
    cmp index.html "$root/index.html"
    cmp students.png "$root/students.png"
    backup=$(mktemp /etc/nginx/giacmoduc65.backup.XXXXXX)
    cp -p "$site" "$backup"
    echo "Backup: $backup"
else
    mkdir -m 755 "$root"
    fresh=yes
fi
rollback() {
    if [[ "$fresh" == yes ]]; then
        unlink "$site" || true
        unlink "$root/index.html" || true
        unlink "$root/students.png" || true
        rmdir "$root"
    else
        cp -p "$backup" "$site"
    fi
    if [[ "${loaded:-}" == yes ]]; then systemctl reload nginx; fi
}
trap rollback EXIT
if [[ "$fresh" == yes ]]; then install -m 644 index.html students.png "$root/"; fi
install -m 644 giacmoduc.conf "$site"
nginx -t
loaded=yes
systemctl reload nginx
sleep 1
check '' index.html
check students.png students.png
trap - EXIT
echo "OK http://$domain/"
