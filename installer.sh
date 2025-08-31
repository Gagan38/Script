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
mkdir -p ~/.shortcuts

echo "[*] Writing share.sh script..."
cat > ~/.shortcuts/share.sh << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
cd ~/storage
python -m http.server 5000 >/dev/null 2>&1 &
server_pid=$!
sleep 3
link=$(cloudflared tunnel --url http://localhost:5000 --no-autoupdate 2>&1 | grep -m1 "https://")
termux-notification --title "File Share" --content "Tap to open link" --button1-text "Open" --button1-action "termux-open-url $link"
termux-open-url "$link"
wait $server_pid
EOF

chmod +x ~/.shortcuts/share.sh

echo "[*] Done!"
echo "➡️ Now add the Termux:Widget to your home screen and select 'share.sh'."
