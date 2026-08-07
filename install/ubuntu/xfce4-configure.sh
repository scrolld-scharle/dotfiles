#!/bin/bash

#
# Setup xfce4 desktop preferences. This configures the taskbar panel as well as preferences.
#
# There are clumsy commands xfce4-panel commands to modify the panel configuration. They are opaque and
# unintuitive since they are modifying an XML file. Rather than using the commands, the XML file that
# control panel settings (xfce4-panel.xml) is managed directly by chezmoi. 
#
# DO NOT RUN ANY COMMANDS ON THE xfce4-panel CHANNEL. It will clobber the XML file managed by chezmoi.
#
# The preferences are adjusted via xfconf-query commands.
#

# Cannot use '-u' since DISPLAY var might be unbound
set -e

# xfconf-query talks to the xfconfd settings daemon over the D-Bus session bus.
# Outside a live desktop session (e.g. headless first-time provisioning) there
# is no session bus, so start a private one and re-exec under it. In a real
# session DBUS_SESSION_BUS_ADDRESS is already set and this is skipped.
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    export _XFCE4_CONFIGURE_PRIVATE_BUS=1
    exec dbus-run-session -- "$0" "$@"
fi

# Wait for xfconfd to finish flushing the perchannel XML. Its writes are
# debounced (~10s) and atomic (<channel>.xml.new then rename), so trust the
# settled state only once no .new temp files remain and the dir listing has held
# steady. Polls every <increment> seconds up to <duration> seconds total
# (bounded so a stall can't hang the apply); requires the settled state to hold
# ~2s to ride out the gaps between per-channel writes.
wait_for_xfconf_flush() {
    local increment="$1" duration="$2"
    local xfconf_dir="${XDG_CONFIG_HOME:-${HOME}/.config}/xfce4/xfconf/xfce-perchannel-xml"
    local iters hold_needed prev="" hold=0 written pending cur
    iters=$(awk "BEGIN { print int(${duration} / ${increment}) }")
    hold_needed=$(awk "BEGIN { print int(2 / ${increment}) }")
    for _ in $(seq 1 "${iters}"); do
        sleep "${increment}"
        # Settled means: at least one channel file exists (writes have begun and
        # the ~10s debounce has elapsed), no atomic-write temp file is pending,
        # and the set of files + mtimes has not changed since the last sample.
        written=$(ls "${xfconf_dir}"/*.xml 2>/dev/null || true)
        pending=$(ls "${xfconf_dir}"/*.xml.new 2>/dev/null || true)
        cur=$(ls -l --full-time "${xfconf_dir}"/*.xml 2>/dev/null || true)
        if [ -n "${written}" ] && [ -z "${pending}" ] && [ "${cur}" = "${prev}" ]; then
            hold=$((hold + 1))
            if [ "${hold}" -ge "${hold_needed}" ]; then
                break
            fi
        else
            hold=0
        fi
        prev="${cur}"
    done
}

# If the user is logged into a desktop session, kill the panel and restore at the end
if [ -n "${DISPLAY}" ]; then
    xfce4-panel --quit 2>/dev/null || true
fi

# Application super-key (Windows key) shortcuts
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>1" --create --type string --set "terminator"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>2" --create --type string --set "google-chrome"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Alt>F2" --create --type string --set "xfce4-appfinder"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Alt>F3" --create --type string --set "xfrun4"

# Print screen application and cursor highlight keyboard shortcuts
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/Print" --create --type string --set "flameshot gui"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>space" --create --type string --set "xfce4-find-cursor"

# Workspace and window movement
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Super>Left" --create --type string --set "left_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Super>Right" --create --type string --set "right_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Alt>Left" --create --type string --set "move_window_to_monitor_left_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Alt>Right" --create --type string --set "move_window_to_monitor_right_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Left" --create --type string --set "move_window_left_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Right" --create --type string --set "move_window_right_workspace_key"

# Theme and desktop preferences
xfconf-query -n -c xfwm4 -p "/general/workspace_count" --set 4 --type int
xfconf-query -n -c xfwm4 -p "/general/cycle_workspaces" --set true --type bool
xfconf-query -n -c xfwm4 -p "/general/wrap_cycle" --set false --type bool
xfconf-query -c thunar-volman -p "/autobrowse/enabled" --set false --type bool
xfconf-query -c xsettings -p "/Net/ThemeName" --set "Greybird-dark" --type string
xfconf-query -n -c xfce4-desktop -p "/desktop-icons/primary" --create --type bool --set true
xfconf-query -n -c xfce4-desktop -p "/desktop-icons/file-icons/show-home" --set false --type bool
xfconf-query -n -c xfce4-desktop -p "/desktop-icons/file-icons/show-trash" --set false --type bool
xfconf-query -n -c xfce4-desktop -p "/desktop-icons/file-icons/show-filesystem" --set true --type bool
xfconf-query -n -c xfce4-desktop -p "/desktop-icons/file-icons/show-removable" --set true --type bool

# Power manager on battery and AC
xfconf-query -n -c xfce4-power-manager -p "/xfce4-power-manager/blank-on-battery" --set 10 --type int
xfconf-query -n -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-battery-sleep" --set 30 --type int
xfconf-query -n -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-battery-off" --set 60 --type int
xfconf-query -n -c xfce4-power-manager -p "/xfce4-power-manager/blank-on-ac" --set 0 --type int
xfconf-query -n -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-ac-sleep" --set 0 --type int
xfconf-query -n -c xfce4-power-manager -p "/xfce4-power-manager/dpms-on-ac-off" --set 0 --type int

# When we started a private session bus above, wait for xfconfd to flush the
# settings to disk before this script exits and tears the bus (and daemon) down,
# else they never reach the perchannel XML.
if [ -n "${_XFCE4_CONFIGURE_PRIVATE_BUS:-}" ]; then
    wait_for_xfconf_flush 0.2 30
fi

#
# DO NOT MODIFY xfce4-panel CHANNEL HERE, MODIFY xfce4-panel.xml DIRECTLY
#

# Restore the panel if in a live session
if [ -n "${DISPLAY}" ]; then
    xfce4-panel &
fi

