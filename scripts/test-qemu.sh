#!/usr/bin/env bash
set -euo pipefail

ISO_PATH="${1:-}"
if [[ -z "${ISO_PATH}" ]]; then
    ISO_PATH="$(find ./output -maxdepth 2 -name '*.iso' 2>/dev/null | head -n 1 || true)"
fi

if [[ -z "${ISO_PATH}" || ! -f "${ISO_PATH}" ]]; then
    echo "Usage: $0 /path/to/vorpal-live.iso" >&2
    exit 1
fi

OVMF_CODE=""
for candidate in \
    /usr/share/edk2/x64/OVMF_CODE.4m.fd \
    /usr/share/edk2/x64/OVMF.4m.fd \
    /usr/share/edk2-ovmf/x64/OVMF_CODE.4m.fd \
    /usr/share/edk2-ovmf/x64/OVMF_CODE.fd \
    /usr/share/OVMF/OVMF_CODE_4M.fd \
    /usr/share/OVMF/OVMF_CODE.fd; do
    if [[ -f "${candidate}" ]]; then
        OVMF_CODE="${candidate}"
        break
    fi
done

QEMU_ARGS=(
    -enable-kvm
    -cpu host
    -m 4096
    -smp 4
    -machine q35
    -cdrom "${ISO_PATH}"
    -boot d
    -device virtio-vga-gl
    -display "gtk,gl=on"
    -audiodev "pa,id=snd0"
    -device ich9-intel-hda
    -device "hda-duplex,audiodev=snd0"
    -nic "user,model=virtio-net-pci"
)

if [[ -n "${OVMF_CODE}" ]]; then
    echo "Using UEFI firmware: ${OVMF_CODE}"
    QEMU_ARGS+=( -drive "if=pflash,format=raw,readonly=on,file=${OVMF_CODE}" )
else
    echo "Warning: OVMF firmware not found; attempting legacy BIOS boot." >&2
fi

exec qemu-system-x86_64 "${QEMU_ARGS[@]}"
