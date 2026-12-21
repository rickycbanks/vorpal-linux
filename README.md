# Vorpal Linux

A Fedora 45-based Wayland Linux distribution built around the [noctalia.dev](https://noctalia.dev) stack.

## Core Stack

- **Display Manager / Greeter:** `greetd` + **Noctalia Greeter** (`noctalia-greeter`)
- **Compositor:** **Umbriel** (`umbriel`) + `xdg-desktop-portal-umbriel`
- **Shell:** **Noctalia Shell** (`noctalia`)
- **File Manager:** **Luciole** (`luciole`) + `gvfs`
- **Bundled MVP Apps:** **Kitty** (`kitty`) and **Chromium** (`chromium`)

Packages are sourced from official **Fedora 45** repositories and [Terra 45](https://terra.fyralabs.com/).

## MVP Scope

- Traditional DNF-based **Fedora 45 (`x86_64`)** Live ISO built with **KIWI NG** in GitHub Actions.
- Boots directly to **Noctalia Greeter**.
- Live-only (no installer yet).
- Published as a single `.iso` + `.sha256` on GitHub Releases (`< 2 GiB`).

## Live Credentials

- **Username:** `liveuser`
- **Password:** `liveuser`
- Passwordless `sudo` is enabled for the live session.

## Default Keybinds (Umbriel)

| Binding | Action |
|---------|--------|
| `Mod` | Toggle Noctalia launcher |
| `Mod+Return` | Open Kitty terminal |
| `Mod+E` | Open Luciole file manager |
| `Mod+B` | Open Chromium browser |
| `Mod+Q` | Close focused window |
| `Mod+O` | Toggle workspace overview |
| `Mod+T` | Toggle floating |
| `Mod+M` / `Mod+F` | Maximize to edges / Fullscreen |
| `Mod+1..9` | Switch workspace |
| `Mod+Escape` | Quit session |

See [kiwi/root/etc/skel/.config/umbriel/config.toml](kiwi/root/etc/skel/.config/umbriel/config.toml) for the full default configuration.

## Local Validation & Testing

```bash
# Validate XML, TOML, shell scripts, and workflow YAML
bash scripts/validate.sh

# Boot a built or downloaded Live ISO in QEMU (UEFI + KVM)
bash scripts/test-qemu.sh path/to/vorpal-live-45-x86_64-*.iso
```

### USB / Ventoy Note

- When booting via **Ventoy**, use **Ventoy 1.1.18 or newer** (older versions hit Fedora 43–45 `dracut-111` hook incompatibilities such as `modprobe: FATAL: Module auto not found`).
- If you hit issues with an older Ventoy build, switch to **GRUB2 mode** in Ventoy or write the ISO directly with `dd` / Fedora Media Writer.

## CI & Releases

- [validate.yml](.github/workflows/validate.yml) validates `kiwi/config.xml`, TOML configs, shell scripts, and verifies every declared package resolves against Fedora 45 + Terra 45.
- [build-iso.yml](.github/workflows/build-iso.yml) builds the Live ISO with KIWI NG inside `registry.fedoraproject.org/fedora:45`, verifies the `< 2 GiB` limit, uploads the artifact, and publishes a GitHub Release on `v*` tags.
