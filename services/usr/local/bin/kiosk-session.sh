#!/bin/bash
metacity --replace &
systemctl --user start kiosk
unclutter &
xset -dpms      # disable DPMS (Energy Star) features.',
xset s off      # disable screen saver',
xset s noblank  # don\'t blank the video device',
/usr/local/bin/fsline --view

