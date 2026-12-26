#!/usr/bin/env bash
# Vorpal Toolbox module: displays
set -euo pipefail

C_RESET="${C_RESET:-}"
C_BOLD="${C_BOLD:-}"
C_GREEN="${C_GREEN:-}"
C_ORANGE="${C_ORANGE:-}"

UMBRIEL_CONF="${XDG_CONFIG_HOME:-${HOME}/.config}/umbriel/config.toml"

printf '%s%s==> Display Outputs & Umbriel Config%s\n' "${C_BOLD}" "${C_GREEN}" "${C_RESET}"
echo

if command -v wlr-randr >/dev/null 2>&1; then
    wlr-randr || true
else
    echo "Connected DRM connectors:"
    for status_file in /sys/class/drm/card*-*/status; do
        [[ -f "${status_file}" ]] || continue
        conn="$(basename "$(dirname "${status_file}")")"
        state="$(cat "${status_file}")"
        printf '  %-24s %s\n' "${conn}" "${state}"
    done
fi

echo
printf '%sUmbriel config:%s %s\n' "${C_BOLD}" "${C_RESET}" "${UMBRIEL_CONF}"

if command -v umbriel >/dev/null 2>&1 && [[ -f "${UMBRIEL_CONF}" ]]; then
    echo "Validating configuration..."
    umbriel config validate || true
fi

if [[ "${1:-}" == "edit" ]]; then
    "${EDITOR:-nano}" "${UMBRIEL_CONF}"
    if command -v umbriel >/dev/null 2>&1; then
        umbriel config validate || true
    fi
else
    echo
    printf '%sTip:%s Run %svorpal displays edit%s to edit monitor rules in Umbriel.\n' "${C_ORANGE}" "${C_RESET}" "${C_BOLD}" "${C_RESET}"
fi
