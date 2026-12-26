%post --log=/var/log/vorpal-postinstall.log
if [ -x /usr/local/libexec/vorpal-postinstall-cleanup ]; then
    /usr/local/libexec/vorpal-postinstall-cleanup
fi

# Ensure Plymouth Vorpal theme + LUKS decrypt support are baked into installed initramfs
if command -v plymouth-set-default-theme >/dev/null 2>&1; then
    plymouth-set-default-theme vorpal || true
fi
if command -v dracut >/dev/null 2>&1; then
    dracut --regenerate-all --force || true
fi
%end
