#!/bin/bash

set -euxo pipefail

#======================================
# KIWI environment
#--------------------------------------
test -f /.kconfig && . /.kconfig
test -f /.profile && . /.profile

# shellcheck disable=SC2154
echo "Configure image: [${kiwi_iname}]-[${kiwi_profiles}]..."

#======================================
# Clear machine-specific state
#--------------------------------------
rm -f /etc/machine-id
: > /etc/machine-id
rm -f /var/lib/systemd/random-seed

#======================================
# OS Identity (resilient against fedora-release updates)
#--------------------------------------
if [ -f /usr/lib/vorpal-os-release ]; then
	ln -sf /usr/lib/vorpal-os-release /etc/os-release
	ln -sf /usr/lib/vorpal-os-release /usr/lib/os-release
fi

#======================================
# Executable permissions for staged helpers & installer
#--------------------------------------
chmod 0755 /usr/local/libexec/vorpal-flathub-setup 2>/dev/null || true
chmod 0755 /usr/local/libexec/vorpal-postinstall-cleanup 2>/dev/null || true
chmod 0755 /usr/local/lib/vorpal-toolbox/vorpal-toolbox 2>/dev/null || true
chmod 0755 /usr/local/lib/vorpal-toolbox/modules/*.sh 2>/dev/null || true
chmod +x /usr/bin/liveinst 2>/dev/null || true

#======================================
# Update icon cache for Vorpal distributor icons
#--------------------------------------
if command -v gtk-update-icon-cache >/dev/null 2>&1 && [ -d /usr/share/icons/hicolor ]; then
	gtk-update-icon-cache -f /usr/share/icons/hicolor || true
fi

#======================================
# Configure Plymouth theme
#--------------------------------------
if command -v plymouth-set-default-theme >/dev/null 2>&1 && [ -d /usr/share/plymouth/themes/vorpal ]; then
	plymouth-set-default-theme vorpal || true
fi

#======================================
# Configure GRUB defaults & theme
#--------------------------------------
mkdir -p /etc/default
touch /etc/default/grub
for key in GRUB_DEFAULT GRUB_DISABLE_SUBMENU GRUB_DISABLE_RECOVERY GRUB_THEME GRUB_CMDLINE_LINUX_DEFAULT; do
	sed -i "/^${key}=/d" /etc/default/grub
done
cat >> /etc/default/grub << 'EOF'
GRUB_DEFAULT=saved
GRUB_DISABLE_SUBMENU=true
GRUB_DISABLE_RECOVERY=true
GRUB_THEME="/boot/grub2/themes/vorpal/theme.txt"
GRUB_CMDLINE_LINUX_DEFAULT="rhgb quiet"
EOF

#======================================
# Lock root account (use liveuser + sudo)
#--------------------------------------
if command -v passwd >/dev/null 2>&1; then
	passwd -d root
	passwd -l root
else
	usermod -L root
fi

#======================================
# Create liveuser (liveuser / liveuser)
#--------------------------------------
if ! id -u liveuser >/dev/null 2>&1; then
	useradd -m -G wheel,video,audio,input -s /bin/bash -c "Vorpal Live User" liveuser
fi
echo "liveuser:liveuser" | chpasswd
cp -a /etc/skel/. /home/liveuser/
chown -R liveuser:liveuser /home/liveuser
chmod 0440 /etc/sudoers.d/liveuser

#======================================
# Ensure greetd user owns Noctalia Greeter state
#--------------------------------------
if id -u greetd >/dev/null 2>&1; then
	mkdir -p /var/lib/noctalia-greeter
	chown -R greetd:greetd /var/lib/noctalia-greeter
	chmod 0750 /var/lib/noctalia-greeter
	chmod 0644 /var/lib/noctalia-greeter/greeter.toml
fi

#======================================
# Custom authselect profile (password-clean login/system-auth;
# Noctalia handles lockscreen fingerprint via D-Bus without blocking)
#--------------------------------------
if command -v authselect >/dev/null 2>&1; then
	if [ ! -d /etc/authselect/custom/vorpal ]; then
		authselect create-profile vorpal -b local --symlink-meta --symlink-dconf || true
	fi
	if [ -d /etc/authselect/custom/vorpal ]; then
		authselect select custom/vorpal --force || true
	fi
fi

#======================================
# Ensure Noctalia Greeter / greetd PAM setup + pam_oo7 keyring unlock
#--------------------------------------
if [ -x /usr/share/noctalia-greeter/setup_greetd_pam.sh ]; then
	/usr/share/noctalia-greeter/setup_greetd_pam.sh || true
fi

if [ -f /etc/pam.d/greetd ]; then
	if ! grep -q 'pam_oo7\.so' /etc/pam.d/greetd; then
		cat >> /etc/pam.d/greetd << 'EOF'

# Vorpal Linux oo7 keyring unlock on login
auth       optional     pam_oo7.so
password   optional     pam_oo7.so use_authtok
session    optional     pam_oo7.so auto_start
EOF
	fi
fi

# Enable oo7-daemon user service globally (works around Fedora 45 greetd session gap)
if [ -e /usr/lib/systemd/user/oo7-daemon.service ]; then
	systemctl --global enable oo7-daemon.service || true
fi

#======================================
# Configure firewalld default zone (Alpha: FedoraWorkstation; Beta: tighten to public)
#--------------------------------------
if [ -f /etc/firewalld/firewalld.conf ]; then
	if grep -q '^DefaultZone=' /etc/firewalld/firewalld.conf; then
		sed -i 's/^DefaultZone=.*/DefaultZone=FedoraWorkstation/' /etc/firewalld/firewalld.conf
	else
		echo 'DefaultZone=FedoraWorkstation' >> /etc/firewalld/firewalld.conf
	fi
fi

#======================================
# Enable core services & default target
#--------------------------------------
systemctl set-default graphical.target
systemctl enable greetd.service
systemctl enable NetworkManager.service
systemctl enable systemd-resolved.service
systemctl enable firewalld.service || true
systemctl enable chronyd.service || true
systemctl enable bluetooth.service || true
systemctl enable vorpal-flathub-setup.service || true
systemctl enable vorpal-installed-cleanup.service || true

for dm in gdm sddm lightdm; do
	systemctl disable "${dm}.service" 2>/dev/null || true
done

#======================================
# SELinux enforcing + ExecMod boolean for Wayland/GPU compatibility
#--------------------------------------
if [ -f /etc/selinux/config ]; then
	sed -i 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
fi
if command -v setsebool >/dev/null 2>&1; then
	setsebool -P selinuxuser_execmod 1 || true
fi

#======================================
# Pre-label modified paths for read-only live filesystem
#--------------------------------------
if command -v restorecon >/dev/null 2>&1; then
	restorecon -Rv \
		/etc/anaconda \
		/etc/authselect \
		/etc/dnf \
		/etc/dracut.conf.d \
		/etc/firewalld \
		/etc/greetd \
		/etc/pam.d \
		/etc/plymouth \
		/etc/skel \
		/etc/sudoers.d/liveuser \
		/etc/sysctl.d \
		/etc/sysconfig/livesys \
		/etc/systemd \
		/usr/local/bin \
		/usr/local/lib/vorpal-toolbox \
		/usr/local/libexec \
		/usr/share/backgrounds/vorpal \
		/usr/share/icons/hicolor \
		/usr/share/plymouth/themes/vorpal \
		/var/lib/noctalia-greeter \
		/home/liveuser || true
fi

exit 0
