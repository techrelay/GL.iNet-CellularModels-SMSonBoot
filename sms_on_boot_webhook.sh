#!/bin/sh
LOG="/tmp/sms_on_boot_webhook.log"
STATE="/etc/sms_on_boot_webhook.last"
COOLDOWN=300   # seconds (5 min)

WEBHOOK_URL=""   # set in /etc/sms_on_boot_webhook.conf or edit here
AUTH_HEADER=""   # optional, e.g. "Authorization: Bearer <token>"

CONF="/etc/sms_on_boot_webhook.conf"
if [ -f "$CONF" ]; then
  # shellcheck disable=SC1090
  . "$CONF"
fi

log() { echo "[$(date '+%F %T')] $*" >> "$LOG"; }

find_active_wan_iface() {
  dev="$(ip route 2>/dev/null | awk '/^default /{for(i=1;i<=NF;i++) if($i=="dev"){print $(i+1); exit}}')"
  if [ -n "$dev" ]; then
    case "$dev" in
      lo|br-lan|lan*|eth*|en*|wl*|wlan*|phy*|ap*|bat*|ifb*|docker*|veth*|tun*|wg*|tailscale* ) ;;
      * )
        ip -4 addr show dev "$dev" 2>/dev/null | grep -q "inet " && { echo "$dev"; return 0; }
        ;;
    esac
  fi

  for dev in $(ls /sys/class/net 2>/dev/null); do
    case "$dev" in
      rmnet*|wwan*|usb*|cdc*|mhi*|ccmni* )
        ip -4 addr show dev "$dev" 2>/dev/null | grep -q "inet " && { echo "$dev"; return 0; }
        ;;
    esac
  done

  return 1
}

now="$(date +%s)"
if [ -f "$STATE" ]; then
  last="$(cat "$STATE" 2>/dev/null | tr -dc '0-9')"
  if [ -n "$last" ] && [ $((now-last)) -lt "$COOLDOWN" ]; then
    log "Cooldown active ($((now-last))s < ${COOLDOWN}s), skipping."
    exit 0
  fi
fi

if ! command -v curl >/dev/null 2>&1; then
  log "ERROR: curl not found."
  exit 1
fi

if [ -z "$WEBHOOK_URL" ]; then
  log "ERROR: WEBHOOK_URL not set."
  exit 1
fi

WAN_IFACE="$(find_active_wan_iface || true)"
WAN_IP=""
if [ -n "$WAN_IFACE" ]; then
  WAN_IP="$(ip -4 addr show dev "$WAN_IFACE" 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1 | head -n1)"
fi

DEVICE="$(hostname 2>/dev/null || echo "glinet")"
TIME="$(date '+%F %T %Z')"

payload="$(printf '{"device":"%s","time":"%s","wan_iface":"%s","wan_ip":"%s"}' \
  "$DEVICE" "$TIME" "${WAN_IFACE:-}" "${WAN_IP:-}")"

log "Sending webhook to $WEBHOOK_URL"
if [ -n "$AUTH_HEADER" ]; then
  RESP="$(curl -sS -X POST "$WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -H "$AUTH_HEADER" \
    -d "$payload" 2>>"$LOG" || true)"
else
  RESP="$(curl -sS -X POST "$WEBHOOK_URL" \
    -H "Content-Type: application/json" \
    -d "$payload" 2>>"$LOG" || true)"
fi

echo "[$(date '+%F %T')] Webhook response: $RESP" >> "$LOG"

if [ -n "$RESP" ]; then
  log "Webhook sent."
  echo "$now" > "$STATE"
  exit 0
fi

log "Webhook failed."
exit 1
