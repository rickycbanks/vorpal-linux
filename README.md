# Vorpal Linux

> *"Through and through, the vorpal blade went snicker-snack."*

A traditional mutable (`dnf5`), Fedora 45-based Wayland Linux distribution built around the [noctalia.dev](https://noctalia.dev) stack.

**Current Target:** Alpha 1 — **`0.0.1` (*Slithy Toves*)**

## Core Stack

- **OS Model:** Traditional mutable Fedora (`dnf5`), **not** atomic/immutable (`bootc`/`rpm-ostree`)
- **Repositories:** Official **Fedora 45** + [Terra 45](https://terra.fyralabs.com/) + **RPM Fusion (Free & Non-Free)** + **Flathub** (auto-registered)
- **Display Manager / Greeter:** `greetd` + **Noctalia Greeter** (`noctalia-greeter`)
- **Compositor:** **Umbriel** (`umbriel`) + `xdg-desktop-portal-umbriel`
- **Shell:** **Noctalia Shell** (`noctalia`) with built-in Polkit agent (`shell.polkit_agent = true`)
- **File Manager:** **Luciole** (`luciole`) + `gvfs`
- **Software Store & Updates:** **COSMIC Store** (`cosmic-store` + `PackageKit-backend-dnf5` + Flatpak) and **`topgrade`**
- **Installer:** **Anaconda WebUI** (`anaconda-live` + `anaconda-webui`, `liveinst`) *(Readymade fallback if ISO exceeds 2 GiB)*
- **Security & Auth:** SELinux `enforcing`, `firewalld` (`FedoraWorkstation` zone for Alpha), **`oo7`** Secret Service (`oo7-daemon` + `oo7-portal` + `pam_oo7`), `fprintd` + custom `authselect` profile (`custom/vorpal`), `systemd-resolved` `DNSOverTLS=opportunistic`, `chrony`
- **Bundled Baseline:** RPM Fusion codecs (`ffmpeg`, GStreamer, `mesa-va-drivers-freeworld`), `bluez`, `fwupd`, `podman`, `distrobox`, `kitty`, `chromium`, `fastfetch`, `7zip`, `unzip`, `zstd`, JetBrains Mono & Inter fonts

## Live Credentials

- **Username:** `liveuser`
- **Password:** `liveuser`
- Passwordless `sudo` is enabled on the **live session only**. Installing Vorpal Linux automatically removes `liveuser`, `/etc/sudoers.d/liveuser`, and `default = "liveuser"` from Noctalia Greeter.

## Vorpal Toolbox (`vorpal`)

Run `vorpal` (or `vorpal-toolbox`) for an interactive menu, or invoke modules directly:

- `vorpal update` — Update RPMs, Flatpaks, and firmware (`topgrade`, with `dnf5`/`flatpak`/`fwupdmgr` fallback)
- `vorpal fingerprint` — Check reader hardware, enroll/verify/delete fingerprints, and inspect PAM status
- `vorpal displays` — Inspect connected Wayland outputs and validate/edit `~/.config/umbriel/config.toml`
- `vorpal firewall` — Inspect `firewalld` rules and switch between `FedoraWorkstation` and `public`
- `vorpal info` — Display themed `fastfetch` summary plus OS, SELinux, firewall, `oo7`, and Flatpak status

## Default Keybinds (Umbriel)

| Binding | Action |
|---------|--------|
| `Mod` | Toggle Noctalia launcher |
| `Mod+Return` | Open Kitty terminal |
| `Mod+E` | Open Luciole file manager |
| `Mod+B` | Open Chromium browser |
| `Mod+S` | Open COSMIC Store |
| `Mod+Shift+V` | Open Vorpal Toolbox |
| `Mod+Q` | Close focused window |
| `Mod+O` | Toggle workspace overview |
| `Mod+T` | Toggle floating |
| `Mod+M` / `Mod+F` | Maximize to edges / Fullscreen |
| `Mod+1..9` | Switch workspace |
| `Mod+Escape` | Quit session |

See [config.toml](kiwi/root/etc/skel/.config/umbriel/config.toml) for the full default configuration.

## Versioning & Codenames

- **Alpha (`0.0.x`):** *Slithy Toves* (Alpha 1 = `0.0.1`)
- **Beta (`0.x.y`):** *Bandersnatch*
- **Stable (`x.y.z`):** *Tulgey Wood* (`1.0.0`)

See [branding/README.md](branding/README.md) for brand identity rules and asset specifications.

## Roadmap

### Alpha (`0.0.x` — *Slithy Toves*)
- Traditional Fedora 45 + Terra 45 + RPM Fusion + Flathub base
- Anaconda WebUI live installer + live-to-installed cleanup & LUKS Plymouth splash
- Vorpal dark branding pack across GRUB2, Plymouth, Noctalia, Umbriel, Kitty, and `fastfetch`
- `oo7` Secret Service, `fprintd` + custom `authselect` profile, `firewalld` (`FedoraWorkstation`)
- In-repo `toolbox/` CLI/TUI scaffold

### Beta (`0.x.y` — *Bandersnatch*)
- **Tighten `firewalld` default zone from `FedoraWorkstation` to `public`**
- Expand Vorpal Toolbox modules and split `toolbox/` into a standalone repo/RPM
- Multi-hardware laptop & desktop testing (AMD, Intel, NVIDIA, fingerprint readers)
- Dedicated GitHub Pages site and documentation

### Stable (`1.0.0` — *Tulgey Wood*)
- Audited release process, reproducible CI checks, and stable upgrade path across Fedora releases

## Local Validation & Testing

```bash
# 1. Stage canonical branding/ and toolbox/ assets into kiwi/root/
bash scripts/stage-assets.sh

# 2. Validate XML, TOML, JSON, shell scripts, and workflow YAML
bash scripts/validate.sh

# 3. Boot a built or downloaded Live ISO in QEMU (UEFI + KVM)
bash scripts/test-qemu.sh path/to/vorpal-linux-x86_64-*.iso
```

### USB / Ventoy Note

- When booting via **Ventoy**, use **Ventoy 1.1.18 or newer** (older versions hit Fedora 43–45 `dracut-111` hook incompatibilities such as `modprobe: FATAL: Module auto not found`).
- If you hit issues with an older Ventoy build, switch to **GRUB2 mode** in Ventoy or write the ISO directly with `dd` / Fedora Media Writer.

## CI & Releases

- [validate.yml](.github/workflows/validate.yml) stages assets, validates configs/scripts, and verifies every declared package resolves against Fedora 45 + Terra 45 + RPM Fusion 45.
- [build-iso.yml](.github/workflows/build-iso.yml) stages assets, builds the Live ISO with KIWI NG inside `registry.fedoraproject.org/fedora:45`, enforces the `< 2 GiB` GitHub Release limit, uploads the artifact, and publishes a GitHub Release on `v*` tags.
