#!/bin/bash
set -e

export PORT=${PORT:-8080}
export SCREEN_WIDTH=${SCREEN_WIDTH:-1600}
export SCREEN_HEIGHT=${SCREEN_HEIGHT:-900}
export SCREEN_DEPTH=${SCREEN_DEPTH:-24}

echo "=========================================="
echo " Kali Linux Full Desktop — Railway"
echo " noVNC      : 0.0.0.0:${PORT}"
echo " code-server: 0.0.0.0:8443"
echo " Ollama     : 0.0.0.0:11434"
echo "=========================================="

# Clean stale X locks
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 2>/dev/null || true

# Dirs
mkdir -p /root/.config/xfce4/xfconf/xfce-perchannel-xml
mkdir -p /root/.config/code-server
mkdir -p /root/Desktop
mkdir -p /root/Tools
mkdir -p /root/Wordlists
mkdir -p /root/Scripts

# Apply XFCE4 settings
/xfce4-settings.sh

# Pull Hermes model (background, non-blocking)
if command -v ollama &>/dev/null; then
  nohup bash -c "sleep 15 && ollama pull hermes3" > /var/log/ollama-pull.log 2>&1 &
  echo "[*] Hermes3 pull scheduled (background)"
fi

exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf
