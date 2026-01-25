#!/bin/sh
set -eu

WEBHOOK_URL=""
AUTH_HEADER=""
REPO_RAW_BASE="https://raw.githubusercontent.com/techrelay/GL.iNet-CellularModels-SMSonBoot/main"
CONF="/etc/sms_on_boot_webhook.conf"

usage() {
  cat <<'EOF'
SMS on Boot - Webhook Installer

Usage:
  install_webhook.sh --url https://example.com/hook [--auth-header "Authorization: Bearer token"]

Examples:
  install_webhook.sh --url https://example.com/hook
  install_webhook.sh --url https://example.com/hook --auth-header "Authorization: Bearer mytoken"
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --url) WEBHOOK_URL="${2:-}"; shift 2 ;;
    --auth-header) AUTH_HEADER="${2:-}"; shift 2 ;;
    --) shift; break ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 1 ;;
  esac
done

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root." >&2
  exit 1
fi

if [ -z "$WEBHOOK_URL" ]; then
  echo "ERROR: --url is required." >&2
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "ERROR: curl not found. Install requires curl access." >&2
  exit 1
fi

echo "[*] Downloading sms_on_boot_webhook.sh..."
curl -fsSL "$REPO_RAW_BASE/sms_on_boot_webhook.sh" -o /usr/bin/sms_on_boot_webhook.sh
chmod +x /usr/bin/sms_on_boot_webhook.sh

echo "[*] Writing config $CONF ..."
umask 077
{
  echo "WEBHOOK_URL=\"$WEBHOOK_URL\""
  echo "AUTH_HEADER=\"$AUTH_HEADER\""
} > "$CONF"

echo "[*] Creating init.d service..."
cat > /etc/init.d/sms_on_boot_webhook <<'EOF'
#!/bin/sh /etc/rc.common
START=99
start() {
  /usr/bin/sms_on_boot_webhook.sh &
}
EOF

chmod +x /etc/init.d/sms_on_boot_webhook
/etc/init.d/sms_on_boot_webhook enable

echo "[OK] Installed Webhook version."
echo "To test immediately (no reboot required):"
echo "  rm -f /etc/sms_on_boot_webhook.last"
echo "  /usr/bin/sms_on_boot_webhook.sh"
echo "  cat /tmp/sms_on_boot_webhook.log"
