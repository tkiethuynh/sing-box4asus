#!/bin/sh
# Non-interactive deployer for customized sing-box4asus onto an Asuswrt-Merlin router.
# Usage: ROUTER_HOST=router sh deploy.sh
set -e

SCRIPT_DIR="$(cd "$(dirname -- "$0")" 2>/dev/null && pwd || pwd)"
ROUTER_HOST="${ROUTER_HOST:-router}"

sh "$SCRIPT_DIR/validate.sh"

ssh -o ConnectTimeout=5 "$ROUTER_HOST" 'mkdir -p /jffs/addons/sing-box-script /opt/root/sing-box/configs /opt/bin'
tar -C "$SCRIPT_DIR" -czf - sbs sbs-auto-update sbs-lang-en sbs-lang-ru | ssh -o ConnectTimeout=5 "$ROUTER_HOST" 'tar -xzf - -C /jffs/addons/sing-box-script/'
ssh -o ConnectTimeout=5 "$ROUTER_HOST" '
set -e
chmod 755 /jffs/addons/sing-box-script/sbs /jffs/addons/sing-box-script/sbs-auto-update
chmod 664 /jffs/addons/sing-box-script/sbs-lang-en /jffs/addons/sing-box-script/sbs-lang-ru
ln -sf /jffs/addons/sing-box-script/sbs /opt/bin/sbs
ln -sf /jffs/addons/sing-box-script/sbs-auto-update /opt/bin/sbs-auto-update
/jffs/addons/sing-box-script/sbs regen-monitor
/opt/bin/sbs-auto-update --install-cron
echo "Deployed sbs & sbs-auto-update (symlinks in /opt/bin), regenerated sbs-monitor, and installed cron."
'
