# kodi-tv

Turns a spare Linux laptop or mini-PC into a TV box. Kodi is the menu, each streaming service opens full screen in Firefox with uBlock Origin, and a phone is the remote.

## Set up a new machine

1. Install **Linux Mint Xfce** and connect it to the internet and the TV (HDMI).
2. In a terminal:

   ```bash
   sudo apt install -y git
   git clone https://github.com/Giles-de-Streel/kodi-tv.git
   sudo kodi-tv/setup.sh
   sudo reboot
   ```

   The machine is named `kodi`. For a second one, give it its own name: `sudo kodi-tv/setup.sh kodi-bedroom`.
3. **Phone remote:** on a phone on the same Wi-Fi, open `http://kodi.local:8090` (use your machine's name). Then use the browser's **Add to Home screen**. If the name doesn't open, use the machine's IP address, with `http://` typed in front.
4. **Kodi add-ons (optional):** in Kodi, Add-ons > Install from repository > Video add-ons > **Internet Archive** and **YouTube**. Restart the machine and their tiles appear.
5. Sign in to each streaming service once.

The setup logs in without a password at start-up and turns off sleep and screen locking, so use it on a machine that only does TV.

**Tested on:** Linux Mint 22.3 Xfce, Dell Latitude E7470. Xubuntu and Debian Xfce should work but are untested. Other desktops and non-apt distros are refused.

## Using it

Everything on the phone remote is on one screen:

- **Touchpad** (top half): slide to move the pointer, tap to click, two fingers to scroll in any direction. The bar on its right scrolls too: drag it, or tap or hold its arrows.
- **Services:** one tap opens one.
- **Buttons:** back to Kodi, back, arrows and OK, play/pause, full screen (or stop, in Kodi), volume.
- **Speak:** tap the microphone on the phone's keyboard and talk. It understands "open" plus a service name, "pause", "volume up", "go back", "scroll down", "full screen" and "home". Anything else is typed on the TV, followed by Enter. The phone's keyboard does the speech recognition, so its privacy settings apply.
- **Type:** the same, with the keyboard.

On the machine's own keyboard, **F12** goes back to Kodi.

Anyone on the same network can use the remote, guests included. To make each new phone enter a one-time code from the TV first, run `~/.local/bin/tv-web --require-code on` on the machine (`off` to undo, `--forget` to unpair every phone). It uses plain HTTP, so don't type passwords through it on a Wi-Fi network you don't trust.

**KDE Connect** (optional) works as a second remote: pair the phone with the machine and the same buttons appear under **Run command**.

## Change the services

Edit `~/tv-services.txt` on the machine, one `Name | web address` (or Kodi add-on id) per line, with `#` in front to hide one. Restart the machine to update both the Kodi tiles and the phone buttons. `config/services.txt` is the starting list for new machines; an existing list is never overwritten.

## Update a machine

```bash
cd ~/kodi-tv && git pull && sudo ./setup.sh
```

Add the machine's name after `setup.sh` if it isn't `kodi`.

## Built with

All open source: [Kodi](https://kodi.tv), [Firefox](https://www.mozilla.org/firefox/), [uBlock Origin](https://github.com/gorhill/uBlock), [KDE Connect](https://kdeconnect.kde.org), Python and Linux Mint. The scripts here are MIT licensed.

One exception: paid services such as Netflix and HBO Max need Widevine, Google's closed-source copy-protection module. Firefox downloads it by itself. Without it those services won't play; YouTube, PBS and the Internet Archive don't generally need it.

## What's in here

| Path | What it does |
|---|---|
| `setup.sh` | Installs everything; safe to re-run |
| `bin/tv-session` | Runs at login: picks TV picture and sound, starts Kodi, follows HDMI plugging |
| `bin/tv-menu` | Builds the Kodi tiles from the services list |
| `bin/tv-launch.py`, `bin/tv-open` | Open a service in full-screen Firefox |
| `bin/tv-home` | Close Firefox, back to Kodi |
| `bin/tv-phone`, `bin/tv-remote` | Build the KDE Connect buttons, and do what they say |
| `bin/tv-web`, `web/remote.html`, `config/kodi-tv-remote.service` | The phone remote and its small web server (port 8090) |
| `bin/kodi-do` | Send a command to the running Kodi |
| `config/policies.json` | Firefox: uBlock Origin, DRM, autoplay |

**Not backed up here, on purpose:** streaming sign-ins, phone pairing keys and Wi-Fi passwords. Those are set up again on each machine.

The tag `working-2026-12-23` is the exact version confirmed working on the first laptop.
