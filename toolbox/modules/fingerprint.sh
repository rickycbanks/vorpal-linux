#!/usr/bin/env bash
# Vorpal Toolbox module: fingerprint
set -euo pipefail

C_RESET="${C_RESET:-}"
C_BOLD="${C_BOLD:-}"
C_GREEN="${C_GREEN:-}"
C_ORANGE="${C_ORANGE:-}"
C_MUTED="${C_MUTED:-}"

printf '%s%s==> Fingerprint Management%s\n' "${C_BOLD}" "${C_GREEN}" "${C_RESET}"

if ! command -v fprintd-list >/dev/null 2>&1; then
    echo "${C_ORANGE}fprintd is not installed.${C_RESET}" >&2
    exit 1
fi

check_pam_status() {
    echo
    printf '%sPAM Integration Status:%s\n' "${C_BOLD}" "${C_RESET}"
    for svc in sudo polkit-1 greetd; do
        local f="/etc/pam.d/${svc}"
        if [[ -f "${f}" ]] && grep -q 'pam_fprintd\.so' "${f}"; then
            printf '  %-10s %senabled%s\n' "${svc}:" "${C_GREEN}" "${C_RESET}"
        else
            printf '  %-10s %spassword-only%s\n' "${svc}:" "${C_MUTED}" "${C_RESET}"
        fi
    done
    echo "  lockscreen: handled in parallel by Noctalia Shell over fprintd D-Bus"
}

action="${1:-menu}"
case "${action}" in
    list|status)
        fprintd-list "${USER}" || true
        check_pam_status
        ;;
    enroll)
        fprintd-enroll "${USER}"
        ;;
    verify)
        fprintd-verify "${USER}"
        ;;
    delete)
        fprintd-delete "${USER}"
        ;;
    *)
        fprintd-list "${USER}" || echo "${C_ORANGE}No fingerprint reader detected or no prints enrolled.${C_RESET}"
        check_pam_status
        echo
        printf '  %s1)%s Enroll fingerprint\n' "${C_ORANGE}" "${C_RESET}"
        printf '  %s2)%s Verify fingerprint\n' "${C_ORANGE}" "${C_RESET}"
        printf '  %s3)%s Delete enrolled fingerprints\n' "${C_ORANGE}" "${C_RESET}"
        printf '  %sq)%s Back\n\n' "${C_ORANGE}" "${C_RESET}"
        read -rp "  Select action: " choice || exit 0
        case "${choice}" in
            1) fprintd-enroll "${USER}" ;;
            2) fprintd-verify "${USER}" ;;
            3) fprintd-delete "${USER}" ;;
            q|Q|"") exit 0 ;;
            *) echo "${C_ORANGE}Invalid choice.${C_RESET}" ;;
        esac
        ;;
esac
