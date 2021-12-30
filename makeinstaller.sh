#!/bin/bash
python3.8 setup.py bdist_wheel
pushd wheels
rm -f ./*
python3.8 -m pip wheel touch_calibrator h11 cryptography pyopenssl urllib3
python3.8 -m pip wheel ..
popd
rm -f services.tar.gz
tar --group=root --owner=root czf services.tar.gz -C services .
rm -f installer.tar.gz
tar czf installer.tar.gz ./installer.sh ./wheels ./services.tar.gz
rm -f kiosk-installer.sfx
cat installer.tar.gz | md5sum > installer.tar.gz.md5
cat sfx.sh installer.tar.gz.md5 installer.tar.gz > kiosk-installer.sfx
chmod +x kiosk-installer.sfx