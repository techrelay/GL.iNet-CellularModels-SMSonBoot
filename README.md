# 📡 GL.iNet Cellular SMS on Boot

Send an SMS from a **GL.iNet cellular router** when it boots — ideal for alerts after **power outages** or unexpected reboots.

This project targets **GL.iNet / OpenWrt firmware** that includes the built-in `sendsms` utility (for example: **GL-XE3000** (**Puli AX**), **GL-X3000** (**Spitz AX**) and other cellular models). It also includes a **Textbelt** option for devices without a cellular modem, plus a **Webhook** option for custom integrations.

---

## ✨ Features

- 📲 Sends an SMS on router boot
- 🔌 Great for power-outage notifications
- 🌐 Automatically detects the active cellular WAN interface
- 🕒 Built-in cooldown to prevent SMS spam
- 🛠 Uses GL.iNet’s native `sendsms` backend (same path as the web UI)
- 🌐 Optional webhook delivery for custom integrations

---

## ✅ Prerequisites

- Root access on the router (`ssh root@<router-ip>`)
- Internet access to fetch installer scripts
- For the **sendsms** version: GL.iNet firmware with `sendsms` available
- For the **Textbelt** version: a Textbelt API key
- For the **Webhook** version: an HTTP endpoint URL (and optional auth header)

## 🚀 One-Line Install

Replace `<YOURNUMBER>` with the phone number that should receive the SMS:

Example including country code: +13038675309

For the textbelt version replace `<YOURNUMBER>` and `<YOUR_TEXTBELT_KEY>`

```sh
# SENDSMS (Cellular SIM) Version
sh -c "$(curl -fsSL https://raw.githubusercontent.com/techrelay/GL.iNet-CellularModels-SMSonBoot/main/install.sh)" -- <YOURNUMBER>

# Textbelt Version
sh -c "$(curl -fsSL https://raw.githubusercontent.com/techrelay/GL.iNet-CellularModels-SMSonBoot/main/install_textbelt.sh)" -- <YOURNUMBER> <YOUR_TEXTBELT_KEY>

# Combined Version (interactive, no arguments)
sh -c "$(curl -fsSL https://raw.githubusercontent.com/techrelay/GL.iNet-CellularModels-SMSonBoot/main/install_combined.sh)"

# Webhook Version (HTTP endpoint)
sh -c "$(curl -fsSL https://raw.githubusercontent.com/techrelay/GL.iNet-CellularModels-SMSonBoot/main/install_webhook.sh)" -- --url <WEBHOOK_URL> [--auth-header "Authorization: Bearer <TOKEN>"]
```

  ![35BF6268-8DBB-4A14-99C2-8406653029FB_1_105_c](https://github.com/user-attachments/assets/0372f6cc-ef24-485f-a133-c45d68f73a19)

---

## 🧰 Manual Install (no curl on router)

### Option A: sendsms (Cellular SIM)
1. Copy `sms_on_boot.sh` to `/usr/bin/sms_on_boot.sh`
2. Edit the `PHONE` value inside the script.
3. Create an init script:
   ```sh
   cat > /etc/init.d/sms_on_boot <<'EOF'
   #!/bin/sh /etc/rc.common
   START=99
   start() {
     /usr/bin/sms_on_boot.sh &
   }
   EOF
   chmod +x /etc/init.d/sms_on_boot
   /etc/init.d/sms_on_boot enable
   ```

### Option B: Textbelt
1. Copy `sms_on_boot_textbelt.sh` to `/usr/bin/sms_on_boot_textbelt.sh`
2. Edit `PHONE` and `TEXTBELT_KEY` inside the script.
3. Create an init script:
   ```sh
   cat > /etc/init.d/sms_on_boot_textbelt <<'EOF'
   #!/bin/sh /etc/rc.common
   START=99
   start() {
     /usr/bin/sms_on_boot_textbelt.sh &
   }
   EOF
   chmod +x /etc/init.d/sms_on_boot_textbelt
   /etc/init.d/sms_on_boot_textbelt enable
   ```

### Option C: Combined (prefers one, falls back to the other)
1. Copy `sms_on_boot_combined.sh` to `/usr/bin/sms_on_boot_combined.sh`
2. Create `/etc/sms_on_boot_combined.conf`:
   ```sh
   cat > /etc/sms_on_boot_combined.conf <<'EOF'
   PHONE="+17192291657"
   PREFER="textbelt" # or sendsms
   TEXTBELT_KEY="textbelt"
   EOF
   chmod 600 /etc/sms_on_boot_combined.conf
   ```
3. Create init script:
   ```sh
   cat > /etc/init.d/sms_on_boot_combined <<'EOF'
   #!/bin/sh /etc/rc.common
   START=99
   start() {
     /usr/bin/sms_on_boot_combined.sh &
   }
   EOF
   chmod +x /etc/init.d/sms_on_boot_combined
   /etc/init.d/sms_on_boot_combined enable
   ```

### Option D: Webhook (HTTP endpoint)
1. Copy `sms_on_boot_webhook.sh` to `/usr/bin/sms_on_boot_webhook.sh`
2. Create `/etc/sms_on_boot_webhook.conf`:
   ```sh
   cat > /etc/sms_on_boot_webhook.conf <<'EOF'
   WEBHOOK_URL="https://example.com/hooks/router-boot"
   AUTH_HEADER="Authorization: Bearer yourtoken"
   EOF
   chmod 600 /etc/sms_on_boot_webhook.conf
   ```
3. Create an init script:
   ```sh
   cat > /etc/init.d/sms_on_boot_webhook <<'EOF'
   #!/bin/sh /etc/rc.common
   START=99
   start() {
     /usr/bin/sms_on_boot_webhook.sh &
   }
   EOF
   chmod +x /etc/init.d/sms_on_boot_webhook
   /etc/init.d/sms_on_boot_webhook enable
   ```

---

## 🔧 Configuration & Logs

- **Cooldown:** Each script has a `COOLDOWN` setting (default 300s) to prevent SMS spam.
- **Phone/keys:** Update `PHONE` (and `TEXTBELT_KEY` for Textbelt) directly in the script files, `/etc/sms_on_boot_combined.conf` for combined, or `/etc/sms_on_boot_webhook.conf` for webhook.
- **Logs:**
  - `/tmp/sms_on_boot.log`
  - `/tmp/sms_on_boot_textbelt.log`
  - `/tmp/sms_on_boot_combined.log`
  - `/tmp/sms_on_boot_webhook.log`

## 🧪 Test Without Reboot

```sh
rm -f /etc/sms_on_boot.last && /usr/bin/sms_on_boot.sh && cat /tmp/sms_on_boot.log
```

```sh
rm -f /etc/sms_on_boot_textbelt.last && /usr/bin/sms_on_boot_textbelt.sh && cat /tmp/sms_on_boot_textbelt.log
```

```sh
rm -f /etc/sms_on_boot_combined.last && /usr/bin/sms_on_boot_combined.sh && cat /tmp/sms_on_boot_combined.log
```

```sh
rm -f /etc/sms_on_boot_webhook.last && /usr/bin/sms_on_boot_webhook.sh && cat /tmp/sms_on_boot_webhook.log
```

## 🗑️ Uninstall

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/techrelay/GL.iNet-CellularModels-SMSonBoot/main/uninstall.sh)"
```

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/techrelay/GL.iNet-CellularModels-SMSonBoot/main/uninstall_textbelt.sh)"
```

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/techrelay/GL.iNet-CellularModels-SMSonBoot/main/uninstall_combined.sh)"
```

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/techrelay/GL.iNet-CellularModels-SMSonBoot/main/uninstall_webhook.sh)"
```

---

## 🧩 Troubleshooting

- **No SMS sent?**
  - Check the logs in `/tmp/` (see above).
  - Make sure cooldown isn’t blocking the send (default is 300 seconds).
  - For **sendsms**, ensure your model supports it and your SIM has service.
  - For **Textbelt**, verify the key is valid and has remaining credits.

- **Combined script not sending via the preferred provider?**
  - Double‑check `/etc/sms_on_boot_combined.conf` for `PREFER`, `PHONE`, and `TEXTBELT_KEY`.
  - If `PREFER="sendsms"` but the tool is missing, it will fall back to Textbelt.

- **Want to customize the message?**
  - Edit the `MSG="..."` block in `sms_on_boot*.sh` to add location, contact info, or other details.

- **Webhook format**
  - The webhook payload is JSON with `device`, `time`, `wan_iface`, and `wan_ip`. Adjust fields in `sms_on_boot_webhook.sh` if your endpoint expects a different schema.
