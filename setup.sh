#!/bin/bash
# Turns a Linux laptop or mini-PC into a Kodi TV box. Safe to run again, for example after a git pull.
#   sudo ./setup.sh [machine-name]      (the name defaults to kodi)
# Needs an apt-based distro with the Xfce desktop. Tested on Linux Mint 22.3 Xfce.
set -euo pipefail
[ "$EUID" = 0 ] || { echo "Run with sudo"; exit 1; }
U=${SUDO_USER:-root}
[ "$U" != root ] || { echo "Run with sudo from the normal account that will show the TV screen"; exit 1; }
H=$(getent passwd "$U" | cut -d: -f6)
NAME=${1:-kodi}
[[ $NAME =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ ]] || { echo "Machine name: small letters, numbers and dashes only"; exit 1; }
command -v apt-get >/dev/null || { echo "This needs Linux Mint, Ubuntu or Debian (apt)"; exit 1; }
command -v xfce4-session >/dev/null || { echo "This needs the Xfce desktop (Linux Mint Xfce or Xubuntu)"; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"
as_user() { install -o "$U" -g "$(id -gn "$U")" "$@"; }

echo "== Packages (waits if the system is still updating)"
A=(apt-get -o DPkg::Lock::Timeout=900)
export DEBIAN_FRONTEND=noninteractive
"${A[@]}" update
"${A[@]}" install -y kodi kodi-inputstream-adaptive kdeconnect xdotool avahi-daemon python3-pil \
  libnotify-bin libxtst6 xfconf x11-xserver-utils pulseaudio-utils
if ! command -v firefox >/dev/null && ! command -v firefox-esr >/dev/null; then
  "${A[@]}" install -y firefox || "${A[@]}" install -y firefox-esr
fi

echo "== Launcher and Firefox settings"
rm -f /usr/local/bin/tv-{menu,home,open,session}   # first version put them here
as_user -d "$H/.local" "$H/.local/bin" "$H/.config" "$H/.config/autostart" "$H/.cache" \
  "$H/.local/share" "$H/.local/share/kodi-tv" "$H/.config/systemd" "$H/.config/systemd/user" "$H/.config/systemd/user/default.target.wants"
as_user -m 755 bin/* "$H/.local/bin/"
as_user -m 644 web/remote.html "$H/.local/share/kodi-tv/"
as_user -m 644 config/kodi-tv-remote.service "$H/.config/systemd/user/"
ln -sfn ../kodi-tv-remote.service "$H/.config/systemd/user/default.target.wants/kodi-tv-remote.service"
install -D -m 644 config/policies.json /etc/firefox/policies/policies.json
if [ -d /usr/lib/firefox-esr ]; then install -D -m 644 config/policies.json /etc/firefox-esr/policies/policies.json; fi
[ -e "$H/tv-services.txt" ] || as_user -m 644 config/services.txt "$H/tv-services.txt"

echo "== Start at login; no locking or pop-ups"
printf '[Desktop Entry]\nType=Application\nName=TV session\nExec=%s/.local/bin/tv-session\n' "$H" > "$H/.config/autostart/tv-session.desktop"
for a in light-locker xfce4-screensaver xfce4-power-manager mintwelcome mintupdate update-notifier; do
  if [ -e "/etc/xdg/autostart/$a.desktop" ]; then
    printf '[Desktop Entry]\nType=Application\nName=%s\nHidden=true\n' "$a" > "$H/.config/autostart/$a.desktop"
  fi
done
chown "$U:$(id -gn "$U")" "$H/.config/autostart/"*.desktop

echo "== Log in automatically"
if grep -qsE '^autologin-user=.+' /etc/lightdm/lightdm.conf; then
  echo "already set in /etc/lightdm/lightdm.conf"
elif command -v lightdm >/dev/null; then
  install -d /etc/lightdm/lightdm.conf.d
  printf '[Seat:*]\nautologin-user=%s\nautologin-user-timeout=0\n' "$U" > /etc/lightdm/lightdm.conf.d/90-kodi-tv.conf
else
  echo "(LightDM not found: turn on automatic login yourself)"
fi

echo "== No sleep, ignore the lid"
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
install -d /etc/systemd/logind.conf.d
printf '[Login]\nHandleLidSwitch=ignore\nHandleLidSwitchExternalPower=ignore\nHandleLidSwitchDocked=ignore\n' > /etc/systemd/logind.conf.d/tv.conf

echo "== Automatic updates"
if command -v mintupdate-automation >/dev/null; then
  mintupdate-automation upgrade enable || echo "(could not turn on automatic updates)"
else
  "${A[@]}" install -y unattended-upgrades
  printf 'APT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\n' > /etc/apt/apt.conf.d/20auto-upgrades
fi

if command -v ufw >/dev/null && ufw status | grep -q '^Status: active'; then
  echo "== Firewall: allow the phone remote and KDE Connect"
  ufw allow 8090/tcp
  ufw allow 1714:1764/tcp; ufw allow 1714:1764/udp
fi

echo "== Name: $NAME"
hostnamectl set-hostname "$NAME"
if grep -q '^127\.0\.1\.1' /etc/hosts; then sed -i "s/^127\.0\.1\.1.*/127.0.1.1\t$NAME/" /etc/hosts
else printf '127.0.1.1\t%s\n' "$NAME" >> /etc/hosts; fi
systemctl restart avahi-daemon
echo; echo "SETUP DONE. Restart with: sudo reboot"
echo "Then open the phone remote at http://$NAME.local:8090"
