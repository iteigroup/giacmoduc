#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
site=/etc/nginx/sites-enabled/zz-giacmoduc65
root=/var/www/giacmoduc65
systemctl is-active --quiet nginx
config=$(nginx -T)
if [[ "$config" == *45.117.177.109* || -e "$site" || -L "$site" || -e "$root" ]]; then
    echo "IP hoặc thư mục đã có cấu hình. Dừng để tránh ghi đè."
    exit 1
fi
command -v curl >/dev/null
mkdir -m 755 "$root"
rollback() {
    unlink "$site" || true
    if [[ "${loaded:-}" == yes ]]; then systemctl reload nginx; fi
    unlink "$root/index.html" || true
    unlink "$root/students.png" || true
    rmdir "$root"
}
trap rollback EXIT
install -m 644 index.html students.png "$root/"
install -m 644 giacmoduc.conf "$site"
nginx -t
loaded=yes
systemctl reload nginx
sleep 1
check() {
    curl --noproxy '*' -fsS --max-time 5 -H 'Host: 45.117.177.109' "http://127.0.0.1/$1" | cmp - "$2"
}
check '' index.html
check students.png students.png
trap - EXIT
echo 'OK http://45.117.177.109/'
