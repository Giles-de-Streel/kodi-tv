#!/bin/bash
# Turns this Mint Xfce laptop into a Kodi TV box. Safe to run again.
set -euo pipefail
[ "$EUID" = 0 ] || { echo "Run with sudo"; exit 1; }
U=${SUDO_USER:?run with sudo from the normal account}
H=$(getent passwd "$U" | cut -d: -f6)
cd "$(dirname "$(readlink -f "$0")")"

echo "== Kodi (waits if Mint is still updating)"
A=(apt-get -o DPkg::Lock::Timeout=900)
"${A[@]}" update
DEBIAN_FRONTEND=noninteractive "${A[@]}" install -y kodi xdotool avahi-daemon python3-pil kodi-inputstream-adaptive kdeconnect

echo "== Launcher and Firefox settings"
rm -f /usr/local/bin/tv-{menu,home,open,session}   # first version put them here
install -d -o "$U" -g "$U" "$H/.local/bin"
install -o "$U" -g "$U" -m 755 tv-menu tv-home tv-open tv-session tv-launch.py kodi-do tv-remote tv-phone "$H/.local/bin/"
install -D -m 644 policies.json /etc/firefox/policies/policies.json
[ -e "$H/tv-services.txt" ] || install -o "$U" -g "$U" -m 644 services.txt "$H/tv-services.txt"

echo "== Start at login; no locking or pop-ups"
install -d -o "$U" -g "$U" "$H/.config/autostart"
printf '[Desktop Entry]\nType=Application\nName=TV session\nExec=%s/.local/bin/tv-session\n' "$H" > "$H/.config/autostart/tv-session.desktop"
for a in light-locker xfce4-power-manager mintwelcome mintupdate; do
  if [ -e "/etc/xdg/autostart/$a.desktop" ]; then
    printf '[Desktop Entry]\nType=Application\nName=%s\nHidden=true\n' "$a" > "$H/.config/autostart/$a.desktop"
  fi
done
chown "$U:$U" "$H/.config/autostart/"*.desktop

echo "== No sleep, ignore the lid"
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
install -d /etc/systemd/logind.conf.d
printf '[Login]\nHandleLidSwitch=ignore\nHandleLidSwitchExternalPower=ignore\nHandleLidSwitchDocked=ignore\n' > /etc/systemd/logind.conf.d/tv.conf

echo "== Automatic updates"
mintupdate-automation upgrade enable || echo "(could not turn on automatic updates)"

echo "== Name: kodi"
hostnamectl set-hostname kodi
sed -i 's/^127\.0\.1\.1.*/127.0.1.1\tkodi/' /etc/hosts
systemctl restart avahi-daemon
echo; echo "SETUP DONE. Restart with: sudo reboot"
