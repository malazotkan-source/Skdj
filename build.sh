#!/bin/bash
# Y7 KRD — build helper (runs on macOS, or on GitHub Actions macOS runner)
set -e
echo "== Y7 KRD build =="
export THEOS=${THEOS:-$HOME/theos}

if [ ! -d "$THEOS" ]; then
  echo "[!] Theos ne hat dîtin li $THEOS"
  echo "    git clone --recursive https://github.com/theos/theos.git ~/theos"
  echo "    ~/theos/bin/install-theos"
  exit 1
fi

make clean 2>/dev/null || true
make package FINALPACKAGE=1

echo
echo "== encam / result =="
ls -lh packages/*.deb 2>/dev/null || ls -lh .theos/obj/debug/*.dylib 2>/dev/null || true
echo "Dylib: .theos/obj/debug/Y7KRD.dylib"
