## Fork Customizations (`tkiethuynh/sing-box4asus`)

This fork customizes `Dr4tez/sing-box4asus` for **AdGuard Home + selective Fake-IP + TPROXY + Tailscale** on Asuswrt-Merlin (`RT-AX86U`, kernel `4.1.52`):

- **Safe Tailscale Defaults**: `FW_MARK="0x2000"`, `SELF_MARK="0x4000"`, `ROUTE_TABLE="5553"` (avoids `wan0` table `100`), `RULE_PRIO="100"` (above Tailscale `5210`–`5270`), `AGH_DNS_PORT="5354"` (avoids `avahi-daemon` UDP `5353`), and copies connected `br+` subnet routes into `table 5553` so `src_valid_mark=1` + `rp_filter=1` pass reverse-path checks for LAN TPROXY packets.
- **Declarative Config Builder (`sbs build` / `sbs reload`)**: Generates and validates `config-1.json` (sing-box `1.14` schema) from `sbs-conf`, `/jffs/addons/sing-box-script/domains.txt`, `/jffs/addons/sing-box-script/cidrs.txt`, and optional `rulesets.json`. Drops deprecated `independent_cache`, omits `tproxy` `network` (TCP+UDP), and avoids `auto_detect_interface: true` so dialing Tailscale peers works natively.
- **AdGuard Home Integration & Fail-Safe**: Switches `AdGuardHome.yaml` default upstream to `127.0.0.1:5354` (keeping local `127.0.0.1:553` rules and `0600` perms). On `sbs stop`/`shutdown` or `sbs-monitor` crash loop, removes `SBS-*` chains + `table 5553` and reverts AGH to direct Cloudflare DoT (`tls://1.1.1.1`/`tls://1.0.0.1`). Keeps `tailscale0` TCP MSS `1240` clamping active independently (`sbs mss # sbs-ts-mss`).
- **Standalone Watchdog (`sbs-monitor`)**: Extracted from `sbs` into a first-class script deployed directly by `deploy.sh` (`flock` singleton on `/var/lock/sbs-monitor.lock`, `exec 9>&-` in all subshells, `nvram get` WAN lookup, automatic crash-loop fail-safe to direct AdGuard Home DNS, and `512 KB` `/tmp/sing-box.log` rotation).
- **Standalone Auto-Updater (`sbs-auto-update`)**: Weekly `cru` job (Sun `04:30`, persisted in `services-start` via `/opt/bin/sbs-auto-update`), `flock`-guarded, logged to `/opt/var/log/sbs-update.log` + syslog, summarized in `sbs status` (uses `which jq` for BusyBox `ash`). Auto-updates same major.minor (e.g. `1.14.x` patch-only; minor/major updates are logged for manual review) `SagerNet/sing-box` `linux-arm64-musl` core (`semver_gt`, fail-closed SHA256 digest + `check` + smoke tests + `sing-box.bak` rollback) and `zashboard` UI (`ui.bak` rollback), and monitors `Dr4tez/sing-box4asus` `main` commits without overwriting fork customizations.
- **Non-Interactive Deploy**: `sh validate.sh` and `ROUTER_HOST=router sh deploy.sh` (uses `tar | ssh` since Merlin lacks `sftp-server`).

```sh
/opt/bin/sbs status                # Status + Auto-update + Upstream summary
/opt/bin/sbs reload                # Rebuild config, restart sing-box, flush AGH cache
/opt/bin/sbs-auto-update --check   # Dry-run update check
/opt/bin/sbs-auto-update           # Run updater now
```

---

Вот вам мой скрипт для загрузки, установки, настройки и запуска sing-box на роутерах Asus с прошивкой Мерлина и Entware, установленным на USB носителе. Прилагаются и простые шаблоны файлов конфигурации sing-box для роутера.
Сначала, пожалуйста, прочтите файл Readme-ru.txt.
Информацию по обновлениям можете найти в файле Изменения.txt.

При желании, можете выразить свою благодарность мне по этой ссылке https://yoomoney.ru/to/410012453026652/0


Here is my script for downloading, installing, configuring and running sing-box on Asus routers with Merlin firmware and Entware installed on a USB drive. ASimple templates of sing-box configuration files for the router are also included.
Please read the Readme.txt file first.
You can find information about updates in the Changes.txt file.

If you wish, you can express your gratitude to me at this link https://yoomoney.ru/to/410012453026652/0
