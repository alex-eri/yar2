#!/bin/bash
[ "x$(tail -n+11 $0 | md5sum)" = "x$(head -n10 $0 | tail -n1)" ] || { echo "Архив поврежден" ; exit 1; }
rm -rf ./kiosk-installer
mkdir -p ./kiosk-installer
tail -n+11 $0 | tar xz -C ./kiosk-installer
pushd ./kiosk-installer
./installer.sh
popd
exit
