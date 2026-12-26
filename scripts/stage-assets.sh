#!/usr/bin/env bash
# Stage canonical branding/ and toolbox/ assets into kiwi/root/ before building.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BRANDING="${ROOT_DIR}/branding"
KIWI_ROOT="${ROOT_DIR}/kiwi/root"
TOOLBOX_SRC="${ROOT_DIR}/toolbox"

if [[ ! -d "${BRANDING}" ]]; then
    echo "ERROR: branding/ directory not found at ${BRANDING}" >&2
    exit 1
fi

echo "==> Staging Vorpal Linux branding assets into kiwi/root/"

# OS identity (copied to /usr/lib/vorpal-os-release; /etc/os-release symlinks to it in config.sh)
install -D -m 0644 "${BRANDING}/boot/os-release.vorpal.conf" \
    "${KIWI_ROOT}/usr/lib/vorpal-os-release"

# Hicolor distributor icons
for size in 16 24 32 48 64 128 256 512; do
    src="${BRANDING}/icons/emblem/vorpal-emblem-${size}.png"
    dst="${KIWI_ROOT}/usr/share/icons/hicolor/${size}x${size}/apps/vorpal-linux.png"
    install -D -m 0644 "${src}" "${dst}"
done

install -D -m 0644 "${BRANDING}/icons/svg/vorpal-app-icon.svg" \
    "${KIWI_ROOT}/usr/share/icons/hicolor/scalable/apps/vorpal-linux.svg"
install -D -m 0644 "${BRANDING}/icons/svg/vorpal-emblem-symbolic.svg" \
    "${KIWI_ROOT}/usr/share/icons/hicolor/scalable/places/start-here-symbolic.svg"
install -D -m 0644 "${BRANDING}/icons/svg/vorpal-emblem-symbolic.svg" \
    "${KIWI_ROOT}/usr/share/icons/hicolor/scalable/places/distributor-logo-symbolic.svg"

# Pixmaps
install -D -m 0644 "${BRANDING}/icons/logos/vorpal-logo-dark-bg.png" \
    "${KIWI_ROOT}/usr/share/pixmaps/vorpal-logo-dark.png"
install -D -m 0644 "${BRANDING}/icons/logos/vorpal-logo-light-bg.png" \
    "${KIWI_ROOT}/usr/share/pixmaps/vorpal-logo-light.png"
install -D -m 0644 "${BRANDING}/icons/emblem/vorpal-emblem-256.png" \
    "${KIWI_ROOT}/usr/share/pixmaps/vorpal-emblem.png"
install -D -m 0644 "${BRANDING}/icons/panel-icon/vorpal-panel-32.png" \
    "${KIWI_ROOT}/usr/share/pixmaps/vorpal-panel-32.png"

# Wallpapers
mkdir -p "${KIWI_ROOT}/usr/share/backgrounds/vorpal"
find "${BRANDING}/wallpapers/4k" "${BRANDING}/wallpapers/1440p" -maxdepth 1 -type f -name '*.png' -print0 | \
    xargs -0 -I{} install -m 0644 "{}" "${KIWI_ROOT}/usr/share/backgrounds/vorpal/"
install -D -m 0644 "${BRANDING}/wallpapers/vorpal-wallpapers.xml" \
    "${KIWI_ROOT}/usr/share/gnome-background-properties/vorpal-wallpapers.xml"

# Noctalia color scheme
install -D -m 0644 "${BRANDING}/colors/vorpal-noctalia-scheme.json" \
    "${KIWI_ROOT}/etc/skel/.config/noctalia/colorschemes/Vorpal.json"

# Plymouth theme
rm -rf "${KIWI_ROOT}/usr/share/plymouth/themes/vorpal"
mkdir -p "${KIWI_ROOT}/usr/share/plymouth/themes/vorpal"
find "${BRANDING}/boot/plymouth/vorpal" -maxdepth 1 -type f -print0 | \
    xargs -0 -I{} install -m 0644 "{}" "${KIWI_ROOT}/usr/share/plymouth/themes/vorpal/"

# GRUB2 theme
rm -rf "${KIWI_ROOT}/boot/grub2/themes/vorpal"
mkdir -p "${KIWI_ROOT}/boot/grub2/themes/vorpal"
find "${BRANDING}/boot/grub" -maxdepth 1 -type f -print0 | \
    xargs -0 -I{} install -m 0644 "{}" "${KIWI_ROOT}/boot/grub2/themes/vorpal/"

# Vorpal Toolbox
if [[ -d "${TOOLBOX_SRC}" ]]; then
    echo "==> Staging Vorpal Toolbox into kiwi/root/"
    rm -rf "${KIWI_ROOT}/usr/local/lib/vorpal-toolbox"
    mkdir -p "${KIWI_ROOT}/usr/local/lib/vorpal-toolbox/modules"
    install -m 0755 "${TOOLBOX_SRC}/vorpal-toolbox" \
        "${KIWI_ROOT}/usr/local/lib/vorpal-toolbox/vorpal-toolbox"
    install -m 0644 "${BRANDING}/colors/vorpal-palette.sh" \
        "${KIWI_ROOT}/usr/local/lib/vorpal-toolbox/palette.sh"
    if [[ -d "${TOOLBOX_SRC}/modules" ]]; then
        for mod in "${TOOLBOX_SRC}"/modules/*.sh; do
            [[ -f "${mod}" ]] || continue
            install -m 0755 "${mod}" \
                "${KIWI_ROOT}/usr/local/lib/vorpal-toolbox/modules/$(basename "${mod}")"
        done
    fi
    mkdir -p "${KIWI_ROOT}/usr/local/bin"
    ln -sf /usr/local/lib/vorpal-toolbox/vorpal-toolbox "${KIWI_ROOT}/usr/local/bin/vorpal-toolbox"
    ln -sf /usr/local/lib/vorpal-toolbox/vorpal-toolbox "${KIWI_ROOT}/usr/local/bin/vorpal"
fi

echo "==> Asset staging complete."
