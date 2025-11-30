#!/bin/bash

echo "==> Applying custom kioks setup for OrangePi 3B Debian XFCE"

# ---------- AUTLOGIN ----------
mkdir -p /etc/lightdm/lightdm.conf.d
cat <<EOF >/etc/lightdm/lightdm.conf.d/12-autologin.conf
[Seat:*]
autologin-user=orangepi
autologin-user-timeout=0
user-session=xfce
EOF

# ---------- INSTALL SOFTWARE ----------
apt update
apt install -y chromium x11vnc gpiod libgpiod2 nodejs npm xfce4-terminal

# ---------- ENABLE NODE-RED ----------
npm install -g --unsafe-perm node-red
systemctl enable nodered.service

# ---------- AUTOSTART X11VNC (RDP shared screen) ----------
cat <<EOF >/etc/systemd/system/x11vnc.service
[Unit]
Description=VNC Server for kiosk
After=display-manager.service

[Service]
Type=simple
User=orangepi
ExecStart=/usr/bin/x11vnc -display :0 -forever -shared -usepw
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

mkdir -p /home/orangepi/.vnc
echo "orangepi" | vncpasswd -f >/home/orangepi/.vnc/passwd
chown -R orangepi:orangepi /home/orangepi/.vnc

systemctl enable x11vnc

# ---------- AUTOSTART CHROMIUM KIOSK MODE ----------
mkdir -p /home/orangepi/.config/autostart
cat <<EOF >/home/orangepi/.config/autostart/kiosk-browser.desktop
[Desktop Entry]
Type=Application
Name=Kiosk Browser
Exec=chromium --kiosk https://google.com
EOF
chown -R orangepi:orangepi /home/orangepi/.config

echo "==> Customize completed."
