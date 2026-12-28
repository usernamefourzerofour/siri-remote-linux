# Siri Remote (A2540) on Linux

Pair a 2nd generation Apple TV Siri Remote with a Linux PC, get every button working under X11, and make it reconnect by itself on older Bluetooth chips.

The kernel driver is [Yanndroid/siri-remote-lkm](https://github.com/Yanndroid/siri-remote-lkm). It is not copied here: the installer downloads it and applies a small patch.

## What this fixes

| Problem | Cause | Fix |
|---|---|---|
| The remote does not show up in scans | In pairing mode it has no name, is not marked discoverable, and changes address often | `siri-remote-pair` recognises its Apple advertising data (`07 11`) |
| Pairing fails | The remote asks for pairing itself, and drops the link if nobody accepts | `siri-remote-pair` runs an agent that accepts it |
| It never reconnects | On chips without LL Privacy, the kernel filtered on the remote's fixed address while the remote advertises with rotating ones | `siri-remote-reconnect` registers a BlueZ advertisement monitor, which makes the scan unfiltered |
| TV, Siri and Power do nothing | Their keycodes are above 255, which X11 cannot carry | A driver patch sends Home, Menu and Launch1 instead |

## Tested on

One setup: remote A2540, MacBookPro11,4 (Broadcom BCM20702-family USB Bluetooth, `05ac:8290`), Linux Mint 27, kernel 7.0, BlueZ 5.85, X11 with Xfce, Kodi 21 from Flatpak. Reconnecting was tested by restarting Bluetooth, not across a reboot or suspend. Other models are not supported by the pairing script.

## Install

You need `git`, `patch`, `dkms`, kernel headers, `python3-dbus` and `python3-gi`.

```bash
./install.sh
```

Then pair. Switch off or unpair any Apple TV or iPhone the remote knows, start the script, and hold **Back (‹)** and **Volume Up** for five seconds close to the computer:

```bash
~/.local/bin/siri-remote-pair
```

The installer changes three things outside your home folder: a DKMS module, `/etc/modules-load.d/hid-siriremote.conf`, and `Experimental = true` in `/etc/bluetooth/main.conf` (backup in `main.conf.bak-siriremote`). That setting also turns on BlueZ's other experimental features. `./uninstall.sh` undoes all of it.

With Secure Boot on, you must enrol the DKMS signing key before the module will load.

## Buttons

| Button | Sends |
|---|---|
| Ring | Arrow keys |
| Centre click, touch surface | Left click, pointer |
| Back | `XF86Back` |
| TV | `XF86HomePage` |
| Siri | `Menu` |
| Power | `XF86Launch1` |
| Play/Pause, volume, mute | The usual media keys |

The microphone is not supported.

## Kodi extras (optional)

For the Flatpak version of Kodi. Copy both to `~/.local/bin`; they need `wmctrl` and `xrandr`.

- `kodi/kodi-home`: starts Kodi, or brings it to the front and opens the home screen. Bind it to `XF86HomePage`; Xfce opens the web browser on that key by default.
- `kodi/kodi-start`: turns off X11 desktop scaling while Kodi runs. Otherwise Kodi shows only the top-left part of its picture. Only handles a single active screen.

## Licence

GPL-2.0-or-later, see `LICENSE`. The driver belongs to Yanndroid and declares `MODULE_LICENSE("GPL")`.
