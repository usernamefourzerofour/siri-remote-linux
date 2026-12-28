#!/bin/bash
# Installs the driver (DKMS), the BlueZ setting and the reconnect helper.
# Run as your normal user; it asks for sudo when needed. --build-only changes nothing.
set -euo pipefail
cd "$(dirname "$0")"
UPSTREAM=https://github.com/Yanndroid/siri-remote-lkm
COMMIT=60109a3eb50006193a61f1a990b42af77608be2b
N=hid-siriremote; V=0.1.2
[ "$(id -u)" != 0 ] || { echo "Run as your normal user, not root"; exit 1; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
git clone -q "$UPSTREAM" "$W/up"; git -C "$W/up" checkout -q "$COMMIT"
mkdir "$W/src"; cp "$W"/up/linux/drivers/hid/{hid-siriremote.c,hid-ids.h} driver/{Makefile,dkms.conf} "$W/src/"
for p in x11-keycodes touch-toggle; do patch -s -d "$W/src" -p1 < driver/$p.patch; done
if [ "${1:-}" = --build-only ]; then make -C "$W/src"; echo "Build OK, nothing installed"; exit 0; fi

sudo install -d /usr/src/$N-$V; sudo install -m644 "$W"/src/{hid-siriremote.c,hid-ids.h,Makefile,dkms.conf} /usr/src/$N-$V/
[ -n "$(dkms status $N/$V)" ] || sudo dkms add $N/$V
sudo dkms install $N/$V --force
echo $N | sudo tee /etc/modules-load.d/$N.conf >/dev/null
if [ -d /sys/module/hid_siriremote ]; then sudo modprobe -r hid_siriremote; fi
sudo modprobe hid_siriremote

C=/etc/bluetooth/main.conf
[ -f $C.bak-siriremote ] || sudo cp -p $C $C.bak-siriremote
if grep -q '^Experimental' $C; then sudo sed -i 's/^Experimental.*/Experimental = true/' $C
else sudo sed -i '0,/^\[General\]/s//[General]\nExperimental = true/' $C; fi
sudo systemctl restart bluetooth

install -Dm755 bluetooth/siri-remote-reconnect ~/.local/bin/siri-remote-reconnect
install -Dm755 bluetooth/siri-remote-pair ~/.local/bin/siri-remote-pair
install -Dm644 bluetooth/siri-remote-reconnect.service ~/.config/systemd/user/siri-remote-reconnect.service
systemctl --user daemon-reload; systemctl --user enable --now siri-remote-reconnect
echo "Installed. Now pair the remote with: ~/.local/bin/siri-remote-pair"
