#!/bin/bash
# Undoes install.sh. The pairing itself is kept. Run as your normal user.
set -u
systemctl --user disable --now siri-remote-reconnect
rm -f ~/.config/systemd/user/siri-remote-reconnect.service ~/.local/bin/siri-remote-{reconnect,pair}
sudo sed -i '/^Experimental = true$/d' /etc/bluetooth/main.conf
sudo systemctl restart bluetooth
sudo modprobe -r hid_siriremote
sudo dkms remove hid-siriremote/0.1.1 --all
sudo rm -rf /usr/src/hid-siriremote-0.1.1 /etc/modules-load.d/hid-siriremote.conf
