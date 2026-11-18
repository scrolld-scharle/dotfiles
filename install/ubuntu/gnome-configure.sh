#!/bin/bash
#
# Setup GNOME desktop preferences via gsettings: keybindings, workspaces,
# appearance, and power/lock behaviour. Mirrors the intent of the XFCE
# configure script.
#

set -eu

# gsettings needs a D-Bus session bus, which headless provisioning lacks.
# Start a private one and re-exec; skipped inside a real desktop session.
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    exec dbus-run-session -- "$0" "$@"
fi

# Set a key, unless a system dconf profile has locked it (e.g. Ubuntu ships a
# screenlock/idle policy under /etc/dconf/db that pins these read-only).
gset() {
    if [ "$(gsettings writable "$1" "$2" 2>/dev/null)" != "true" ]; then
        echo "skip (locked by system policy): $1 $2" >&2
        return 0
    fi
    gsettings set "$1" "$2" "$3"
}

kb=org.gnome.settings-daemon.plugins.media-keys
kb_path=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings

# Application launch shortcuts. ghostty is skipped on 22.04 (GTK4 too old);
# fall back to the stock terminal.
terminal=$(command -v ghostty >/dev/null && echo ghostty || echo gnome-terminal)

set_custom_kb() {
    local idx="$1" name="$2" cmd="$3" bind="$4"
    local schema="${kb}.custom-keybinding:${kb_path}/custom${idx}/"
    gset "${schema}" name "${name}"
    gset "${schema}" command "${cmd}"
    gset "${schema}" binding "${bind}"
}

set_custom_kb 0 "Terminal" "${terminal}" "<Super>1"
set_custom_kb 1 "Google Chrome" "google-chrome" "<Super>2"
# QT_QPA_PLATFORM=xcb forces flameshot through XWayland so its overlay spans all
# monitors and tracks the pointer, instead of pinning to the primary.
set_custom_kb 2 "Flameshot" "env QT_QPA_PLATFORM=xcb flameshot gui" "Print"
gset "${kb}" custom-keybindings \
    "['${kb_path}/custom0/', '${kb_path}/custom1/', '${kb_path}/custom2/']"

# Free Print for flameshot: drop GNOME Shell's own screenshot bindings.
gset org.gnome.shell.keybindings show-screenshot-ui "[]"
gset org.gnome.shell.keybindings screenshot "[]"

# Static 4 workspaces spanning all monitors; switch, move-window, move-to-monitor.
gset org.gnome.mutter dynamic-workspaces false
gset org.gnome.mutter workspaces-only-on-primary false
gset org.gnome.desktop.wm.preferences num-workspaces 4
wm=org.gnome.desktop.wm.keybindings
gset "${wm}" switch-to-workspace-left "['<Control><Alt>Left']"
gset "${wm}" switch-to-workspace-right "['<Control><Alt>Right']"
gset "${wm}" move-to-workspace-left "['<Control><Shift><Alt>Left']"
gset "${wm}" move-to-workspace-right "['<Control><Shift><Alt>Right']"
gset "${wm}" move-to-monitor-left "['<Control><Super>Left']"
gset "${wm}" move-to-monitor-right "['<Control><Super>Right']"
gset "${wm}" move-to-monitor-up "['<Control><Super>Up']"
gset "${wm}" move-to-monitor-down "['<Control><Super>Down']"

# Dark appearance.
gset org.gnome.desktop.interface color-scheme prefer-dark
gset org.gnome.desktop.interface gtk-theme Adwaita-dark

# Never suspend on AC; suspend on battery after 30 min. Blank and lock the
# screen after 60 min idle (idle/lock keys are often pinned by system policy).
pwr=org.gnome.settings-daemon.plugins.power
gset "${pwr}" sleep-inactive-ac-type nothing
gset "${pwr}" sleep-inactive-battery-type suspend
gset "${pwr}" sleep-inactive-battery-timeout 1800
gset org.gnome.desktop.session idle-delay 3600
gset org.gnome.desktop.screensaver lock-enabled true
gset org.gnome.desktop.screensaver lock-delay 0
