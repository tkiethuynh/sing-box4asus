#!/bin/sh
# Non-interactive deployer for customized sing-box4asus onto an Asuswrt-Merlin router.
# Usage: ROUTER_HOST=router sh deploy.sh
set -e

SCRIPT_DIR="$(cd "$(dirname -- "$0")" 2>/dev/null && pwd || pwd)"
ROUTER_HOST="${ROUTER_HOST:-router}"

sh "$SCRIPT_DIR/validate.sh"

ssh -o ConnectTimeout=5 "$ROUTER_HOST" 'mkdir -p /jffs/addons/sing-box-script /opt/root/sing-box/configs /opt/bin'
tar --owner=0 --group=0 -C "$SCRIPT_DIR" -czf - sbs sbs-auto-update sbs-lang-en sbs-lang-ru | ssh -o ConnectTimeout=5 "$ROUTER_HOST" 'tar -xzf - -C /jffs/addons/sing-box-script/'
ssh -o ConnectTimeout=5 "$ROUTER_HOST" 'sh -s' <<'EOF'
set -e
chown -R 0:0 /jffs/addons/sing-box-script /opt/root/sing-box
chmod 755 /jffs/addons/sing-box-script /opt/root/sing-box /opt/root/sing-box/configs
chmod 755 /jffs/addons/sing-box-script/sbs /jffs/addons/sing-box-script/sbs-auto-update
chmod 644 /jffs/addons/sing-box-script/sbs-lang-en /jffs/addons/sing-box-script/sbs-lang-ru
[ -f /jffs/addons/sing-box-script/domains.txt ] && chmod 644 /jffs/addons/sing-box-script/domains.txt
[ -f /jffs/addons/sing-box-script/cidrs.txt ] && chmod 644 /jffs/addons/sing-box-script/cidrs.txt
ln -sf /jffs/addons/sing-box-script/sbs /opt/bin/sbs
ln -sf /jffs/addons/sing-box-script/sbs-auto-update /opt/bin/sbs-auto-update
/jffs/addons/sing-box-script/sbs regen-monitor
chmod 755 /jffs/addons/sing-box-script/sbs-monitor
[ -f /opt/root/sing-box/configs/sbs-conf ] && chmod 600 /opt/root/sing-box/configs/sbs-conf
USED_CONF="$(sed -n 's/^[[:space:]]*\(export[[:space:]]\+\)\?USED_CONF=//p' /opt/root/sing-box/configs/sbs-conf 2>/dev/null | head -n 1 | sed 's/[[:space:]]*#.*$//' | tr -d "\"'\r" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
case "$USED_CONF" in
    ""|*/*|*..*) USED_CONF="config-1.json" ;;
esac
for _c in /opt/root/sing-box/configs/config*.json; do
    [ -f "$_c" ] && chmod 600 "$_c"
done
[ -f "/opt/root/sing-box/configs/$USED_CONF" ] && chmod 600 "/opt/root/sing-box/configs/$USED_CONF"
[ -f /opt/root/sing-box/cache.db ] && chmod 640 /opt/root/sing-box/cache.db
[ -f /opt/var/log/sbs-update.log ] && chmod 600 /opt/var/log/sbs-update.log
[ -f /tmp/sing-box.log ] && chmod 600 /tmp/sing-box.log
[ -d /opt/root/sing-box/ui ] && chmod -R go-w /opt/root/sing-box/ui
[ -d /opt/root/sing-box/ui.bak ] && chmod -R go-w /opt/root/sing-box/ui.bak
/opt/bin/sbs-auto-update --install-cron
echo "Deployed sbs & sbs-auto-update (symlinks in /opt/bin), hardened perms, regenerated sbs-monitor, and installed cron."
EOF
