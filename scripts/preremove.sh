#!/bin/sh

# Stop and disable every ntppool-agent@ instance when the package is
# removed. deb and rpm upgrades leave the instances alone; postinstall
# restarts the running ones.
#
# nfpm uses this script for every format, and each passes different
# arguments:
#   deb prerm:         remove, upgrade, deconfigure or failed-upgrade
#   rpm %preun:        0 on erase; on upgrade, the number of versions left (1)
#   apk pre-deinstall: runs only on removal; $1 is the version being removed
#
# On deconfigure the package stays installed and dpkg configures it again
# later, so the instances are left alone, as debhelper does.
case "$1" in
remove | 0) ;;
upgrade | failed-upgrade | deconfigure) exit 0 ;;
*[!0-9]*) ;;
*) exit 0 ;;
esac

if ! command -v systemctl >/dev/null 2>&1; then
    echo "systemctl not found, skipping systemd configuration"
    exit 0
fi

# Globs match only loaded units, and an instance that is enabled but
# stopped may not be loaded. Disabling the template removes the symlinks
# of every enabled instance (checked with systemd 219 to 257);
# list-unit-files does not list template instances. This changes only
# unit files, so it works without a running systemd too, as in an image
# build; a symlink left there would enable the instance again if the
# package is installed later. postremove reloads systemd once the unit
# file is gone.
systemctl --no-reload disable ntppool-agent@.service ||
    echo "ntppool-agent: failed to disable ntppool-agent@ instances" >&2

# See postinstall.sh: /run/systemd/system exists only when systemd is
# running as init.
if [ ! -d /run/systemd/system ]; then
    echo "systemd not running as init, not stopping ntppool-agent@ instances"
    exit 0
fi

# A running instance is always loaded, so the glob finds every one that
# needs stopping. With no matching units it does nothing and exits 0.
systemctl stop 'ntppool-agent@*' ||
    echo "ntppool-agent: failed to stop ntppool-agent@ instances" >&2

systemctl reset-failed 'ntppool-agent@*' 2>/dev/null || true

exit 0
