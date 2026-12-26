#!/usr/bin/env bash
set -euo pipefail

THEME_SRC="$(cd "$(dirname "$0")/plymouth/vorpal" && pwd)"
THEME_DST="/usr/share/plymouth/themes/vorpal"

if [[ $EUID -ne 0 ]]; then
  echo "Run as root (sudo $0)" >&2
  exit 1
fi

echo "Installing Vorpal Linux Plymouth theme to ${THEME_DST}..."
mkdir -p "${THEME_DST}"
cp -av "${THEME_SRC}/." "${THEME_DST}/"

if command -v plymouth-set-default-theme >/dev/null 2>&1; then
  plymouth-set-default-theme -R vorpal
  echo "Done. Vorpal Plymouth theme set as default and initramfs rebuilt."
else
  echo "plymouth-set-default-theme not found (image build context?). Files copied to ${THEME_DST}."
fi
