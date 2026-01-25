#!/bin/sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root." >&2
  exit 1
fi

if [ -x /etc/init.d/sms_on_boot_webhook ]; then
  /etc/init.d/sms_on_boot_webhook disable || true
fi

rm -f /etc/init.d/sms_on_boot_webhook
rm -f /usr/bin/sms_on_boot_webhook.sh
rm -f /etc/sms_on_boot_webhook.conf
rm -f /etc/sms_on_boot_webhook.last

echo "[OK] Uninstalled."
