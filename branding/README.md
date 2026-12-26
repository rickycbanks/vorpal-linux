# Vorpal Linux — Official Branding Pack

> *"Through and through, the vorpal blade went snicker-snack."*

This branding pack contains all canonical visual assets, color tokens, high-resolution wallpapers, vector/raster icon sets, and boot/Plymouth/GRUB themes for **Vorpal Linux** (a Fedora-based Linux distribution running the **Umbriel** window manager and **Noctalia** stack).

It is structured so a human maintainer or an AI coding agent can directly drop these assets into a distro image build (Containerfile/bootc, Kickstart, RPM spec, or GitHub Actions workflow) with zero ambiguity.

---

## 1. Brand Identity & Rules (Strict)

1. **The 45° Sword Angle Rule (Non-Negotiable):**
   - Across every logo, app icon, panel icon, symbolic glyph, and boot emblem, the vorpal sword **MUST remain oriented at a ~45° upward-right angle** (pointing toward 1–2 o'clock).
   - Never rotate the sword vertically, horizontally, or downward.
2. **Color Ratio & Hierarchy (60 / 25 / 15):**
   - **60% Primary:** `Tulgey Forest` (`#1E4620`) — Core identity, primary brand surfaces, app icon background, active focus accents.
   - **25% Secondary:** `Bark Brown` (`#4A301E`) — Structural borders, secondary containers, warm earthy contrast.
   - **15% Tertiary / Action:** `Snicker-Snack Orange` (`#E06024`) — High-energy interactive states, active window borders, notifications, LUKS bullets, progress/throbber highlights.
   - **Support Neutrals & Accents:**
     - `Moss Mint` (`#728A52`) — Soft sage accent for dark-mode primary highlights, badges, and success states.
     - `Deep Shadow` (`#141E16`) — Dark-mode UI container / terminal background.
     - `Parchment Cream` (`#F5EFE4`) — Light-mode surface background and dark-mode primary text.
3. **Typography:**
   - **Wordmark / Display:** Bold geometric sans-serif with clean, sharp terminals (e.g., *Space Grotesk*, *Outfit*, or *Albertus*-inspired display).
   - **System UI:** *Inter*, *Cantarell*, or *Outfit*.
   - **Terminal / Monospace:** *JetBrains Mono* or *Fira Code*.
4. **Release Naming Sequence (Lewis Carroll — *Jabberwocky*):**
   - **Alpha (`0.0.x`, Current — Alpha 1 is `0.0.1`):** `Slithy Toves` (retained across all Alpha releases)
   - **Beta (`0.x.y`):** `Bandersnatch`
   - **Stable (`x.y.z`, GA `1.0.0`):** `Tulgey Wood`
   - **Subsequent Releases (in poem order):** `Borogoves` → `Mome Raths` → `Jubjub` → `Tumtum` → `Snicker-Snack` → `Beamish` → `Galumph`
   - *Rule:* Keep poem-derived names for **OS release codenames only** — do not name system utilities/CLI tools after poem characters unless explicitly approved.

---

## 2. Directory Manifest

```text
branding/
├── README.md                              # This document (brand rules + agent integration guide)
├── brand-guide/
│   └── vorpal-brand-identity-sheet.png    # Visual reference board (palette, icons, ratios)
├── colors/
│   ├── palette.json                       # Canonical machine-readable color tokens (core + semantic)
│   ├── vorpal.css                         # CSS custom properties (dark default + [data-theme="light"])
│   ├── vorpal-dark.toml                   # Dark palette + 16-color ANSI terminal scheme
│   ├── vorpal-light.toml                  # Light palette + 16-color ANSI terminal scheme
│   ├── vorpal-noctalia-scheme.json        # Noctalia color scheme (dark & light material-like tokens)
│   └── vorpal-palette.sh                  # Shell env vars for build scripts, MOTD, fastfetch
├── icons/
│   ├── logos/
│   │   ├── vorpal-logo-light-bg.png       # Full lockup (emblem + dark wordmark), transparent PNG
│   │   ├── vorpal-logo-dark-bg.png        # Full lockup (emblem + cream wordmark), transparent PNG
│   │   └── vorpal-logo-card.png           # Square logo card on Parchment Cream
│   ├── emblem/                            # Full-color circle+sword emblem (transparent PNGs)
│   │   ├── vorpal-emblem-{16..1024}.png   # Sizes: 16, 24, 32, 48, 64, 128, 256, 512, 1024
│   │   └── favicon.ico                    # Multi-resolution ICO for web/docs
│   ├── app-icon/                          # Rounded-square Tulgey Forest (#1E4620) app icons
│   │   └── vorpal-app-{16..512}.png       # Sizes: 16, 24, 32, 48, 64, 128, 256, 512
│   ├── panel-icon/                        # Circular system menu / launcher button icons
│   │   └── vorpal-panel-{16..256}.png     # Sizes: 16, 22, 24, 32, 48, 64, 128, 256
│   ├── monochrome-dark/                   # Deep Shadow (#141E16) silhouette for light panels
│   │   └── vorpal-mono-dark-{16..512}.png # Sizes: 16, 22, 24, 32, 48, 64, 128, 256, 512
│   ├── monochrome-light/                  # Parchment Cream (#F5EFE4) silhouette for dark panels
│   │   └── vorpal-mono-light-{16..512}.png# Sizes: 16, 22, 24, 32, 48, 64, 128, 256, 512
│   └── svg/                               # Scalable vector SVGs
│       ├── vorpal-emblem-symbolic.svg     # Monochrome currentColor (ideal for GTK/Noctalia symbolic)
│       ├── vorpal-emblem-dark.svg         # Deep Shadow (#141E16)
│       ├── vorpal-emblem-light.svg        # Parchment Cream (#F5EFE4)
│       ├── vorpal-app-icon.svg            # Rounded square app icon
│       └── vorpal-panel-icon.svg          # Circular panel icon
├── wallpapers/
│   ├── 4k/                                # 3840x2160 (16:9 UHD)
│   │   ├── vorpal-jabberwocky-dark-4k.png # Nocturnal ink-wash with black border
│   │   └── vorpal-jabberwocky-light-4k.png# Parchment ink-wash with paper border
│   ├── 1440p/                             # 2560x1440 (16:9 QHD)
│   │   ├── vorpal-jabberwocky-dark-1440p.png
│   │   └── vorpal-jabberwocky-light-1440p.png
│   └── vorpal-wallpapers.xml              # Freedesktop/GNOME light+dark wallpaper metadata
└── boot/
    ├── os-release.vorpal.conf             # Reference /etc/os-release branding
    ├── install-plymouth.sh                # Installer script for Fedora/dracut Plymouth theme
    ├── plymouth/vorpal/                   # Complete Plymouth script theme (splash + LUKS prompt)
    │   ├── vorpal.plymouth
    │   ├── vorpal.script
    │   ├── logo.png                       # 256x256 centered emblem
    │   ├── watermark.png                  # Subtle bottom-center VORPAL LINUX wordmark
    │   ├── lock.png                       # Styled LUKS padlock icon
    │   ├── entry.png                      # Styled LUKS passphrase input field
    │   ├── bullet.png                     # Snicker-Snack Orange passphrase bullet
    │   └── throbber-0001..0036.png        # 36-frame animated boot ring
    └── grub/
        ├── theme.txt                      # Minimal dark GRUB2 theme
        └── background.png                 # 1920x1080 dark wallpaper
```

---

## 3. AI Agent Integration Playbook ("Incorporate this branding pack")

When instructed to integrate this branding pack into the **Vorpal Linux** Fedora + Umbriel + Noctalia repository or image build, execute the following steps in order:

### Step 1: OS Identity (`/etc/os-release` & Distributor Logos)
1. Update `/usr/lib/os-release` (and ensure `/etc/os-release` symlinks to it) using `boot/os-release.vorpal.conf` as the canonical template:
   - Keep `ID=vorpal`, `ID_LIKE=fedora`, `LOGO=vorpal-linux`, `ANSI_COLOR="0;32"`, and `VERSION_CODENAME="Slithy Toves"` (for Alpha).
2. Install system distributor icons into `/usr/share/icons/hicolor/`:
   - Copy `icons/emblem/vorpal-emblem-<SIZE>.png` → `/usr/share/icons/hicolor/<SIZE>x<SIZE>/apps/vorpal-linux.png` (and symlink `distributor-logo.png` and `fedora-logo-icon.png` if overriding Fedora defaults).
   - Copy `icons/svg/vorpal-app-icon.svg` → `/usr/share/icons/hicolor/scalable/apps/vorpal-linux.svg`.
   - Copy `icons/svg/vorpal-emblem-symbolic.svg` → `/usr/share/icons/hicolor/scalable/places/start-here-symbolic.svg` (and `distributor-logo-symbolic.svg`).
   - Copy `icons/logos/vorpal-logo-dark-bg.png` → `/usr/share/pixmaps/vorpal-logo-dark.png` and `icons/logos/vorpal-logo-light-bg.png` → `/usr/share/pixmaps/vorpal-logo-light.png`.
   - Run `gtk-update-icon-cache -f /usr/share/icons/hicolor` during image build.

### Step 2: Wallpapers
1. Copy `wallpapers/4k/*.png` and `wallpapers/1440p/*.png` into `/usr/share/backgrounds/vorpal/`.
2. Copy `wallpapers/vorpal-wallpapers.xml` into `/usr/share/gnome-background-properties/vorpal-wallpapers.xml` (for compatibility with standard wallpaper pickers).
3. Set the **default dark wallpaper** to `/usr/share/backgrounds/vorpal/vorpal-jabberwocky-dark-4k.png` and **default light wallpaper** to `/usr/share/backgrounds/vorpal/vorpal-jabberwocky-light-4k.png` in the Noctalia / `/etc/skel` default user configuration.

### Step 3: Noctalia & Umbriel Theming
1. **Noctalia Shell:**
   - Install `colors/vorpal-noctalia-scheme.json` into Noctalia's color scheme directory (e.g., `/etc/skel/.config/noctalia/colorschemes/Vorpal.json` or the system-wide Noctalia schemes path) and configure it as the default scheme.
   - Use `icons/svg/vorpal-emblem-symbolic.svg` (or `icons/panel-icon/vorpal-panel-32.png`) as the default Noctalia launcher/menu button icon.
2. **Umbriel Window Manager:**
   - Pull active/inactive window border colors from `colors/palette.json`:
     - Focused border: `#E06024` (`Snicker-Snack Orange`) or `#728A52` (`Moss Mint`)
     - Unfocused border: `#4A301E` (`Bark Brown`) or `#2A3A2D`
     - Backdrop / empty workspace: `#0E1510` / `#141E16`
3. **Terminal / GTK / Web UI:**
   - Apply `colors/vorpal-dark.toml` (or `vorpal-light.toml`) to the default terminal emulator profile.
   - Import `colors/vorpal.css` for any custom web dashboards, docs, or GTK4/CSS overrides.

### Step 4: Boot Splash (Plymouth) & Bootloader (GRUB2)
1. **Plymouth (supports LUKS passphrase prompts):**
   - Copy `boot/plymouth/vorpal/` to `/usr/share/plymouth/themes/vorpal/`.
   - Ensure `plymouth-plugin-script` is installed in the Fedora image.
   - Set default theme in `/etc/plymouth/plymouthd.conf`:
     ```ini
     [Daemon]
     Theme=vorpal
     ShowDelay=0
     ```
   - Rebuild initramfs (`dracut --regenerate-all --force` or `plymouth-set-default-theme -R vorpal`) during the OS image build.
2. **GRUB2 (Optional if using GRUB instead of systemd-boot):**
   - Copy `boot/grub/` to `/boot/grub2/themes/vorpal/` and set `GRUB_THEME="/boot/grub2/themes/vorpal/theme.txt"` in `/etc/default/grub`.

### Step 5: Verification Checklist
- [ ] All installed icons preserve the ~45° upward-right sword angle.
- [ ] `plymouth-set-default-theme` returns `vorpal` and `dracut` includes `/usr/share/plymouth/themes/vorpal/`.
- [ ] LUKS unlock prompt renders `lock.png`, `entry.png`, and Snicker-Snack Orange `bullet.png`.
- [ ] Noctalia defaults to the Vorpal color scheme and Jabberwocky dark wallpaper (`4k`).
- [ ] `/etc/os-release` reports `Vorpal Linux` and codename `Slithy Toves`.
