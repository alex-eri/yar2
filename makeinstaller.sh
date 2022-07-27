#!/bin/bash
#python3.8 setup.py bdist_wheel
pushd wheels
rm -f ./*
python3.8 -m pip wheel touch_calibrator h11 cryptography pyopenssl urllib3 toml
python3.8 -m pip wheel ../../atm/
python3.8 -m pip wheel ..
python3.8 -m pip wheel /home/eri/Projects/2022/pyshtrih
popd
rm -f services.tar.gz
tar czf services.tar.gz -C services --group=root --owner=root  .
rm -f installer.tar.gz
tar czf installer.tar.gz ./installer.sh ./wheels ./services.tar.gz
rm -f kiosk-installer.sfx
cat installer.tar.gz | md5sum > installer.tar.gz.md5
cat sfx.sh installer.tar.gz.md5 installer.tar.gz > kiosk-installer.sfx
chmod +x kiosk-installer.sfx
