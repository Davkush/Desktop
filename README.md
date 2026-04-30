# Kali Linux Desktop — Railway.com

Full XFCE4 Kali Linux desktop accessible in your browser via noVNC.

## Stack
- **Xvfb** — virtual X11 framebuffer
- **XFCE4** — Kali's default desktop environment with Kali-Dark theme
- **x11vnc** — VNC server on :5901
- **noVNC + websockify** — browser-based VNC client on $PORT
- **supervisord** — process manager for all services

## Deploy

```bash
git init && git add . && git commit -m "kali desktop"
# Push to GitHub → Railway → New Project → Deploy from GitHub
```

After deploy:
1. Railway dashboard → Service → Settings → Networking → **Generate Domain**
2. Open `https://yourapp.up.railway.app` in browser
3. Click **Connect** in noVNC — full Kali desktop loads

## Environment Variables

| Variable        | Default | Description              |
|----------------|---------|--------------------------|
| `PORT`          | `6080`  | noVNC web port (Railway sets automatically) |
| `SCREEN_WIDTH`  | `1600`  | Desktop resolution width |
| `SCREEN_HEIGHT` | `900`   | Desktop resolution height |
| `SCREEN_DEPTH`  | `24`    | Color depth              |

## Included Tools
nmap, netcat, tcpdump, whois, dnsutils, wget, curl, git, vim, htop, fastfetch, python3, chromium

## Add More Tools
Edit the `apt-get install` block in `Dockerfile`:
```dockerfile
metasploit-framework sqlmap hydra aircrack-ng john hashcat
```

## ⚠️ Security
This runs as root with no authentication by default.
For production: set a VNC password via x11vnc `-passwd` flag in `supervisord.conf`.
