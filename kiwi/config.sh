#!/bin/bash

set -euxo pipefail

#======================================
# KIWI environment
#--------------------------------------
test -f /.kconfig && . /.kconfig
test -f /.profile && . /.profile

echo "Configure image: [${kiwi_iname}]-[${kiwi_profiles}]..."

#======================================
# Clear machine-specific state
#--------------------------------------
rm -f /etc/machine-id
: > /etc/machine-id
rm -f /var/lib/systemd/random-seed

#======================================
# Configure GRUB defaults
#--------------------------------------
cat >> /etc/default/grub << 'EOF'
GRUB_DEFAULT=saved
GRUB_DISABLE_SUBMENU=true
GRUB_DISABLE_RECOVERY=true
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
# Ensure Noctalia Greeter / greetd PAM setup
#--------------------------------------
if [ -x /usr/share/noctalia-greeter/setup_greetd_pam.sh ]; then
	/usr/share/noctalia-greeter/setup_greetd_pam.sh || true
fi

#======================================
# Enable core services & default target
#--------------------------------------
systemctl set-default graphical.target
systemctl enable greetd.service
systemctl enable NetworkManager.service
systemctl enable systemd-resolved.service

for dm in gdm sddm lightdm; do
	systemctl disable "${dm}.service" 2>/dev/null || true
done

#======================================
# SELinux ExecMod boolean for Wayland/GPU compatibility
#--------------------------------------
if command -v setsebool >/dev/null 2>&1; then
	setsebool -P selinuxuser_execmod 1 || true
fi

#======================================
# Pre-label modified paths for read-only live filesystem
#--------------------------------------
if command -v restorecon >/dev/null 2>&1; then
	restorecon -Rv /etc/greetd /etc/skel /etc/sudoers.d/liveuser /etc/systemd/system-preset /etc/dracut.conf.d /var/lib/noctalia-greeter /home/liveuser || true
fi

exit 0
