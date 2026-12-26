#!/usr/bin/env bash
# Vorpal Toolbox module: update
set -euo pipefail

C_RESET="${C_RESET:-}"
C_BOLD="${C_BOLD:-}"
C_GREEN="${C_GREEN:-}"
C_ORANGE="${C_ORANGE:-}"

printf '%s%s==> Vorpal System Update%s\n' "${C_BOLD}" "${C_GREEN}" "${C_RESET}"

if command -v topgrade >/dev/null 2>&1; then
    exec topgrade "$@"
fi

echo "${C_ORANGE}topgrade not found — falling back to dnf5, flatpak, and fwupdmgr.${C_RESET}"
echo

if command -v dnf5 >/dev/null 2>&1; then
    echo "==> Updating RPM packages (dnf5)"
    sudo dnf5 upgrade --refresh "$@"
fi

if command -v flatpak >/dev/null 2>&1; then
    echo "==> Updating Flatpak apps"
    flatpak update || true
fi

if command -v fwupdmgr >/dev/null 2>&1; then
    echo "==> Checking firmware updates (fwupdmgr)"
    fwupdmgr refresh --force || true
    fwupdmgr get-updates || true
fi
