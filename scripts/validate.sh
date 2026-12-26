#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCHEMA_PATH="${1:-}"

echo "==> Validating kiwi/config.xml"
xmllint --noout "${ROOT_DIR}/kiwi/config.xml"
if [[ -n "${SCHEMA_PATH}" && -f "${SCHEMA_PATH}" ]]; then
    echo "==> Validating kiwi/config.xml against RelaxNG schema: ${SCHEMA_PATH}"
    xmllint --noout --relaxng "${SCHEMA_PATH}" "${ROOT_DIR}/kiwi/config.xml"
fi

echo "==> Validating TOML files"
python3 - "${ROOT_DIR}" << 'PY'
import pathlib, sys, tomllib

root = pathlib.Path(sys.argv[1])
toml_files = sorted([
    *root.glob("kiwi/root/**/*.toml"),
    *root.glob("branding/colors/*.toml"),
])
if not toml_files:
    raise SystemExit("No TOML files found")
for path in toml_files:
    with path.open("rb") as f:
        tomllib.load(f)
    print(f"  OK  {path.relative_to(root)}")
PY

echo "==> Validating JSON files"
python3 - "${ROOT_DIR}" << 'PY'
import json, pathlib, sys

root = pathlib.Path(sys.argv[1])
json_files = sorted([
    *root.glob("branding/colors/*.json"),
    *root.glob("kiwi/root/**/*.json"),
    *root.glob("kiwi/root/**/*.jsonc"),
])
for path in json_files:
    with path.open("r", encoding="utf-8") as f:
        json.load(f)
    print(f"  OK  {path.relative_to(root)}")
PY

echo "==> Validating shell scripts"
SH_FILES=(
    "${ROOT_DIR}/kiwi/config.sh"
    "${ROOT_DIR}"/scripts/*.sh
    "${ROOT_DIR}/toolbox/vorpal-toolbox"
    "${ROOT_DIR}"/toolbox/modules/*.sh
    "${ROOT_DIR}/kiwi/root/usr/local/libexec/vorpal-flathub-setup"
    "${ROOT_DIR}/kiwi/root/usr/local/libexec/vorpal-postinstall-cleanup"
)
for shfile in "${SH_FILES[@]}"; do
    [[ -f "${shfile}" ]] || continue
    bash -n "${shfile}"
    echo "  OK  ${shfile#"${ROOT_DIR}/"}"
done

if command -v shellcheck >/dev/null 2>&1; then
    shellcheck -S warning "${SH_FILES[@]}"
fi

echo "==> Validating GitHub Actions workflows"
python3 - "${ROOT_DIR}" << 'PY'
import pathlib, sys

root = pathlib.Path(sys.argv[1])
try:
    import yaml
except ImportError:
    print("  SKIP yaml module not installed")
    raise SystemExit(0)

for path in sorted((root / ".github/workflows").glob("*.yml")):
    with path.open("r", encoding="utf-8") as f:
        yaml.safe_load(f)
    print(f"  OK  {path.relative_to(root)}")
PY

echo "==> All validations passed."
