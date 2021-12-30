#!/bin/bash

apt install -y libdouble-conversion3 libpcre2-16-0 libqt5core5a libqt5dbus5 libqt5gui5 \
  libqt5network5 libqt5svg5 libqt5widgets5 libxcb-xinerama0 libxcb-xinput0  \
  qt5-gtk-platformtheme qttranslations5-l10n

dpkg -i deb/*amd64.deb
apt -f install -y


