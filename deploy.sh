#!/bin/sh
# Non-interactive deployer for customized sing-box4asus onto an Asuswrt-Merlin router.
# Usage: ROUTER_HOST=router sh deploy.sh
set -e

SCRIPT_DIR="$(cd "$(dirname -- "$0")" 2>/dev/null && pwd || pwd)"
ROUTER_HOST="${ROUTER_HOST:-router}"

sh "$SCRIPT_DIR/validate.sh"

ssh -o ConnectTimeout=5 "$ROUTER_HOST" 'mkdir -p /jffs/addons/sing-box-script /opt/root/sing-box/configs /opt/bin'
tar -C "$SCRIPT_DIR" -czf - sbs sbs-lang-en sbs-lang-ru | ssh -o ConnectTimeout=5 "$ROUTER_HOST" 'tar -xzf - -C /jffs/addons/sing-box-script/'
ssh -o ConnectTimeout=5 "$ROUTER_HOST" '
set -e
chmod 755 /jffs/addons/sing-box-script/sbs
chmod 664 /jffs/addons/sing-box-script/sbs-lang-en /jffs/addons/sing-box-script/sbs-lang-ru
ln -sf /jffs/addons/sing-box-script/sbs /opt/bin/sbs
/jffs/addons/sing-box-script/sbs regen-monitor
echo "Deployed sbs to /jffs/addons/sing-box-script/sbs (symlink /opt/bin/sbs) and regenerated sbs-monitor."
'
