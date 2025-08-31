#!/data/data/com.termux/files/usr/bin/bash
# ----------------------------
# Termux Auto Installer Script
# ----------------------------

echo "[*] Updating Termux..."
pkg update -y && pkg upgrade -y

echo "[*] Installing required packages..."
pkg install -y python curl termux-api termux-widget

echo "[*] Installing cloudflared..."
pkg install -y cloudflared

echo "[*] Setting up storage..."
termux-setup-storage

echo "[*] Creating shortcuts folder..."
mkdir -p "$HOME/.shortcuts"

echo "[*] Writing share.sh script..."
cat > "$HOME/.shortcuts/share.sh" << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
# Simple File Share Script for Termux Widget

cd "$HOME/storage/shared" || exit 1

# Start a local HTTP server
python -m http.server 5000 >/dev/null 2>&1 &
server_pid=$!

# Give server a few seconds to start
sleep 3

# Start Cloudflared tunnel and capture public URL
link=$(cloudflared tunnel --url http://localhost:5000 --no-autoupdate 2>&1 | grep -m1 -o "https://[0-9a-zA-Z./_-]*")

# Send Android notification with the share link
termux-notification \
  --title "📂 File Share Active" \
  --content "Tap to open link" \
  --button1-text "🌐 Open" \
  --button1-action "termux-open-url $link"

# Also auto-open the link in browser
termux-open-url "$link"

# Keep server running until stopped manually
wait $server_pid
EOF

chmod +x "$HOME/.shortcuts/share.sh"

echo "[*] Done!"
echo "➡️ Now: Add the Termux:Widget to your home screen, then tap 'share.sh' to run the file-sharing server."
