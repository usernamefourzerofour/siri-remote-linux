# Siri Remote (A2540) on Linux

Pair a 2nd generation Apple TV Siri Remote with a Linux PC, get every button working under X11, and make it reconnect by itself on older Bluetooth chips.

The kernel driver is [Yanndroid/siri-remote-lkm](https://github.com/Yanndroid/siri-remote-lkm). It is not copied here: the installer downloads it and applies two small patches.

## What this fixes

| Problem | Cause | Fix |
|---|---|---|
| The remote does not show up in scans | In pairing mode it has no name, is not marked discoverable, and changes address often | `siri-remote-pair` recognises its Apple advertising data (`07 11`) |
| Pairing fails | The remote asks for pairing itself, and drops the link if nobody accepts | `siri-remote-pair` runs an agent that accepts it |
| It never reconnects | On chips without LL Privacy, the kernel filtered on the remote's fixed address while the remote advertises with rotating ones | `siri-remote-reconnect` registers a BlueZ advertisement monitor, which makes the scan unfiltered |
| TV and Siri do nothing | Their keycodes are above 255, which X11 cannot carry | A driver patch sends Home and Menu instead |
| The pointer moves when your thumb brushes the touch surface | The driver always reports touch | A driver patch keeps touch off until you press Power |

## Tested on

One setup: remote A2540, MacBookPro11,4 (Broadcom USB Bluetooth, `05ac:8290`), Linux Mint 27, kernel 7.0, BlueZ 5.85, X11 with Xfce, Kodi 21 from Flatpak. Reconnecting was tested by restarting Bluetooth, not across a reboot or suspend. Other models are not supported by the pairing script.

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
| Centre click | `Enter`, or left click while touch is on |
| Touch surface | Nothing, or the pointer while touch is on |
| Back | `XF86Back` |
| TV | `XF86HomePage` |
| Siri | `Menu` |
| Power | Turns touch on or off; sends no key |
| Play/Pause, volume, mute | The usual media keys |

Touch starts off each time the remote connects, and turns itself off after 30 seconds without use. To change that, set the number of seconds (0 means never):

```bash
echo "options hid-siriremote touch_timeout=60" | sudo tee /etc/modprobe.d/hid-siriremote.conf
```

It takes effect the next time the module loads. To change it right away, write the number to `/sys/module/hid_siriremote/parameters/touch_timeout`.

The microphone is not supported.

## Kodi extras (optional)

For the Flatpak version of Kodi. Copy both to `~/.local/bin`; they need `wmctrl` and `xrandr`.

- `kodi/kodi-home`: starts Kodi, or brings it to the front and opens the home screen. Bind it to `XF86HomePage`; Xfce opens the web browser on that key by default.
- `kodi/kodi-start`: turns off X11 desktop scaling while Kodi runs. Otherwise Kodi shows only the top-left part of its picture. Only handles a single active screen.

## Licence

GPL-2.0-or-later, see `LICENSE`. The driver belongs to Yanndroid and declares `MODULE_LICENSE("GPL")`.
