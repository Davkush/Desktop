#!/bin/bash
XFCONF="/root/.config/xfce4/xfconf/xfce-perchannel-xml"

cat > "$XFCONF/xfwm4.xml" << 'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Kali-Dark"/>
    <property name="title_font" type="string" value="Sans Bold 9"/>
    <property name="button_layout" type="string" value="O|HMC"/>
    <property name="borderless_maximize" type="bool" value="true"/>
  </property>
</channel>
XML

cat > "$XFCONF/xsettings.xml" << 'XML'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Kali-Dark"/>
    <property name="IconThemeName" type="string" value="Flat-Remix-Blue-Dark"/>
  </property>
  <property name="Gtk" type="empty">
    <property name="FontName" type="string" value="Sans 10"/>
    <property name="MonospaceFontName" type="string" value="FiraCode Nerd Font 10"/>
  </property>
</channel>
XML

WALLPAPER=$(find /usr/share/kali-themes /usr/share/backgrounds -name "*.png" 2>/dev/null | head -1)

cat > "$XFCONF/xfce4-desktop.xml" << XML
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitorVirtual1" type="empty">
        <property name="workspace0" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="${WALLPAPER}"/>
        </property>
      </property>
    </property>
  </property>
  <property name="desktop-icons" type="empty">
    <property name="style" type="int" value="2"/>
    <property name="file-icons" type="empty">
      <property name="show-home" type="bool" value="true"/>
      <property name="show-trash" type="bool" value="true"/>
    </property>
  </property>
</channel>
XML

mkdir -p /root/.config/xfce4/terminal
cat > /root/.config/xfce4/terminal/terminalrc << 'TERM'
[Configuration]
FontName=Monospace 11
MiscDefaultGeometry=200x50
ColorForeground=#e0e0e0
ColorBackground=#0d0d0d
ColorCursor=#00c8ff
ColorPalette=#1a1a1a;#e74c3c;#26a65b;#f39c12;#367bf0;#9b59b6;#00c8ff;#e0e0e0;#4a4a4a;#ff6b6b;#2ecc71;#f1c40f;#5b9cf6;#bd93f9;#80e5ff;#ffffff
ScrollingLines=50000
MiscBellType=TERMINAL_BELL_NONE
TERM

# Desktop shortcuts
for name in "Terminal:xfce4-terminal" "Files:thunar" "Mousepad:mousepad" "Chromium:chromium" "Wireshark:wireshark"; do
  n="${name%%:*}"; cmd="${name##*:}"
  cat > "/root/Desktop/${n}.desktop" << DESK
[Desktop Entry]
Version=1.0
Type=Application
Name=${n}
Exec=${cmd}
Icon=${cmd}
Terminal=false
DESK
  chmod +x "/root/Desktop/${n}.desktop"
done

cat > /root/Desktop/VSCode.desktop << 'DESK'
[Desktop Entry]
Version=1.0
Type=Application
Name=VS Code (code-server)
Exec=chromium http://localhost:8443
Icon=code
Terminal=false
DESK
chmod +x /root/Desktop/VSCode.desktop

cat > /root/Desktop/Ollama-Hermes.desktop << 'DESK'
[Desktop Entry]
Version=1.0
Type=Application
Name=Hermes3 Chat
Exec=xfce4-terminal -e "bash -c 'ollama run hermes3; bash'"
Icon=utilities-terminal
Terminal=false
DESK
chmod +x /root/Desktop/Ollama-Hermes.desktop

echo "[*] XFCE4 settings applied"
