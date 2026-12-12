#!/bin/sh

# Reload systemd after the unit file is removed, so it doesn't keep the
# old ntppool-agent@ unit loaded. On upgrade the reload is harmless;
# postinstall reloads too.

if ! command -v systemctl >/dev/null 2>&1; then
    echo "systemctl not found, skipping systemd configuration"
    exit 0
fi

# See postinstall.sh: /run/systemd/system exists only when systemd is
# running as init.
if [ ! -d /run/systemd/system ]; then
    echo "systemd not running as init, skipping systemd configuration"
    exit 0
fi

systemctl daemon-reload ||
    echo "ntppool-agent: systemctl daemon-reload failed" >&2

exit 0
