FROM kalilinux/kali-rolling:latest

ENV DEBIAN_FRONTEND=noninteractive \
    DISPLAY=:1 \
    SCREEN_WIDTH=1600 \
    SCREEN_HEIGHT=900 \
    SCREEN_DEPTH=24 \
    HOME=/root \
    TERM=xterm-256color \
    PATH="/root/.local/bin:/root/.npm-global/bin:/usr/local/go/bin:/root/go/bin:$PATH"

# ── 1. Core system & display ──────────────────────────────────────────────────
RUN apt-get update --fix-missing && apt-get install -y --no-install-recommends \
    xvfb x11vnc novnc websockify \
    dbus-x11 x11-xserver-utils xauth \
    xfce4 xfce4-terminal xfce4-taskmanager xfce4-screenshooter \
    xfce4-whiskermenu-plugin xfce4-clipman-plugin \
    kali-themes kali-defaults kali-menu \
    supervisor \
    fonts-noto-color-emoji fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

# ── 2. Full Kali metapackages ─────────────────────────────────────────────────
RUN apt-get update --fix-missing && apt-get install -y \
    kali-linux-default \
    kali-tools-top10 \
    kali-tools-web \
    kali-tools-passwords \
    kali-tools-wireless \
    kali-tools-exploitation \
    kali-tools-sniffing-spoofing \
    kali-tools-post-exploitation \
    kali-tools-forensics \
    kali-tools-reverse-engineering \
    kali-tools-social-engineering \
    kali-tools-vulnerability \
    kali-tools-information-gathering \
    && rm -rf /var/lib/apt/lists/*

# ── 3. Extra pentesting tools (apt-verified packages only) ────────────────────
RUN apt-get update --fix-missing && apt-get install -y \
    nmap masscan \
    metasploit-framework \
    sqlmap \
    hydra medusa \
    aircrack-ng \
    john hashcat \
    burpsuite \
    wireshark tshark \
    nikto \
    gobuster dirb \
    enum4linux smbclient \
    exploitdb \
    netcat-openbsd socat \
    proxychains4 \
    tor \
    netexec \
    impacket-scripts \
    ffuf \
    wfuzz \
    && rm -rf /var/lib/apt/lists/*

# ── 4. Dev tools & languages ──────────────────────────────────────────────────
RUN apt-get update --fix-missing && apt-get install -y \
    python3 python3-pip python3-venv python3-dev \
    ruby ruby-dev \
    golang \
    nodejs npm \
    git curl wget xz-utils \
    build-essential cmake \
    jq \
    tmux screen \
    vim neovim \
    nano mousepad gedit \
    htop btop \
    bat fd-find ripgrep fzf \
    net-tools iputils-ping traceroute dnsutils whois \
    tcpdump \
    zip unzip p7zip-full \
    chromium \
    fastfetch \
    && rm -rf /var/lib/apt/lists/*

# ── 5. rustscan (binary release — not in apt) ─────────────────────────────────
RUN curl -fsSL https://github.com/RustScan/RustScan/releases/download/2.3.0/rustscan_2.3.0_amd64.deb \
        -o /tmp/rustscan.deb \
    && dpkg -i /tmp/rustscan.deb \
    && rm /tmp/rustscan.deb || true

# ── 6. nuclei (binary release — not in apt) ───────────────────────────────────
RUN curl -fsSL https://github.com/projectdiscovery/nuclei/releases/download/v3.2.9/nuclei_3.2.9_linux_amd64.zip \
        -o /tmp/nuclei.zip \
    && unzip /tmp/nuclei.zip nuclei -d /usr/local/bin/ \
    && chmod +x /usr/local/bin/nuclei \
    && rm /tmp/nuclei.zip || true

# ── 7. Python security libraries (only what apt doesn't provide) ─────────────
# apt already ships: requests, scapy, impacket, cryptography, paramiko, shodan,
# dnspython, pyOpenSSL, flask, fastapi, uvicorn, ipython — don't reinstall them
# --ignore-installed prevents pip fighting debian-managed starlette/websockets
RUN pip3 install --break-system-packages --ignore-installed \
    pwntools \
    frida-tools \
    volatility3 \
    angr \
    ropper \
    pycryptodome

# ── 8. code-server (VS Code in browser) ──────────────────────────────────────
RUN curl -fsSL https://code-server.dev/install.sh | sh

RUN code-server --install-extension ms-python.python \
    && code-server --install-extension golang.go \
    && code-server --install-extension zhuangtongfa.material-theme \
    && code-server --install-extension PKief.material-icon-theme \
    || true

# ── 9. Claude Code CLI ────────────────────────────────────────────────────────
RUN npm install -g @anthropic-ai/claude-code || true

# ── 10. Ollama ────────────────────────────────────────────────────────────────
RUN curl -fsSL https://ollama.com/install.sh | sh || true

# ── 11. Starship prompt ───────────────────────────────────────────────────────
RUN curl -sS https://starship.rs/install.sh | sh -s -- --yes || true

# ── Config files ──────────────────────────────────────────────────────────────
COPY supervisord.conf  /etc/supervisor/conf.d/kali-desktop.conf
COPY start.sh          /start.sh
COPY xfce4-settings.sh /xfce4-settings.sh
COPY bashrc.sh         /root/.bashrc
COPY code-server.yaml  /root/.config/code-server/config.yaml

RUN chmod +x /start.sh /xfce4-settings.sh

EXPOSE 8080

CMD ["/start.sh"]
