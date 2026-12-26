#!/usr/bin/env bash
# Vorpal Toolbox module: firewall
set -euo pipefail

C_RESET="${C_RESET:-}"
C_BOLD="${C_BOLD:-}"
C_GREEN="${C_GREEN:-}"
C_ORANGE="${C_ORANGE:-}"

printf '%s%s==> Firewall (firewalld)%s\n' "${C_BOLD}" "${C_GREEN}" "${C_RESET}"

if ! command -v firewall-cmd >/dev/null 2>&1; then
    echo "${C_ORANGE}firewalld is not installed.${C_RESET}" >&2
    exit 1
fi

show_status() {
    local state default_zone
    state="$(sudo firewall-cmd --state 2>/dev/null || echo 'not running')"
    default_zone="$(firewall-cmd --get-default-zone 2>/dev/null || echo 'unknown')"
    echo "State:        ${state}"
    echo "Default zone: ${default_zone}"
    if [[ "${state}" == "running" ]]; then
        echo
        sudo firewall-cmd --list-all || true
    fi
}

switch_zone() {
    local target="$1"
    echo "==> Setting default firewalld zone to '${target}'"
    sudo firewall-cmd --set-default-zone="${target}"
    show_status
}

action="${1:-status}"
case "${action}" in
    status)
        show_status
        echo
        echo "Switch preset: vorpal firewall public | vorpal firewall workstation"
        ;;
    public)
        switch_zone "public"
        ;;
    workstation|FedoraWorkstation)
        switch_zone "FedoraWorkstation"
        ;;
    *)
        echo "${C_ORANGE}Usage:${C_RESET} vorpal firewall [status|public|workstation]" >&2
        exit 1
        ;;
esac
