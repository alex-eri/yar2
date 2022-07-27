#!/bin/bash

pushd front
yarn generate --force-build --devtools &
popd

rm -rf ~/.pyxbld/
rm -f ./fsline/kiosk.cp*.so
rm -f ./fsline/kiosk.c

python3.8 start.py --test --view --server $@
