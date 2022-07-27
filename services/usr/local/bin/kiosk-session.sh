#!/bin/bash
metacity --replace &
systemctl --user start kiosk
unclutter &
xset -dpms      # disable DPMS (Energy Star) features.',
xset s off      # disable screen saver',
xset s noblank  # don\'t blank the video device',

ARS=($(xdpyinfo | grep dimensions ))
ARS=(${ARS[1]//x/ })
[[ ${ARS[1]} -ge 1200 ]] && HIDPI="--force-device-scale-factor=2"

/usr/local/bin/fsline --view ${HIDPI}
