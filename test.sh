#!/bin/bash

pushd front
yarn generate
popd

rm -rf ~/.pyxbld/
rm -f ./fsline/kiosk.cp*.so
rm -f ./fsline/kiosk.c

python3 start.py --test --view --server $@
