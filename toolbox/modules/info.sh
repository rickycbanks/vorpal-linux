#!/usr/bin/env bash
# Vorpal Toolbox module: info
set -euo pipefail

C_RESET="${C_RESET:-}"
C_BOLD="${C_BOLD:-}"
C_GREEN="${C_GREEN:-}"
C_ORANGE="${C_ORANGE:-}"

if command -v fastfetch >/dev/null 2>&1; then
    fastfetch
    echo
fi

printf '%s%s==> Vorpal System & Security Status%s\n' "${C_BOLD}" "${C_GREEN}" "${C_RESET}"

if [[ -f /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    echo "OS:         ${PRETTY_NAME:-Vorpal Linux}"
fi

if command -v getenforce >/dev/null 2>&1; then
    echo "SELinux:    $(getenforce)"
fi

if command -v firewall-cmd >/dev/null 2>&1; then
    echo "Firewall:   $(firewall-cmd --get-default-zone 2>/dev/null || echo 'unavailable')"
fi

if command -v systemctl >/dev/null 2>&1; then
    keyring_state="$(systemctl --user is-active oo7-daemon.service 2>/dev/null || echo 'inactive')"
    echo "oo7 daemon: ${keyring_state}"
fi

if command -v flatpak >/dev/null 2>&1; then
    remotes="$(flatpak remotes --system --columns=name 2>/dev/null | paste -sd ', ' - || true)"
    echo "Flatpak:    ${remotes:-none}"
fi
