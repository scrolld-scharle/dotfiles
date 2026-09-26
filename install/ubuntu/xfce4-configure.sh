#!/bin/bash

#
# Setup xfce4 desktop preferences. This configures the taskbar panel as well as preferences.
#
# There are clumsy commands xfce4-panel commands to modify the panel configuration. They are opaque and
# unintuitive since they are modifying an XML file. Rather than using the commands, the XML file that
# control panel settings (xfce4-panel.xml) is seeded by chezmoi.
#
# DO NOT RUN ANY COMMANDS ON THE xfce4-panel CHANNEL. It will clobber the panel layout seeded by chezmoi.
#
# The preferences are instead adjusted via xfconf-query commands.
#
# The source file carries the 'create_' attribute so chezmoi writes it once on a fresh machine and never
# touches/manages it again. xfconfd rewrites that file on every session (plugin ids,
# systray known-items, geometry), which a normally managed file would fight on every apply.
#

# Cannot use '-u' since DISPLAY var might be unbound
set -e

# xfconf-query needs a D-Bus session bus, which headless provisioning lacks.
# Start a private one and re-exec; skipped inside a real desktop session.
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

# Shortcut consumers read only /<provider>/custom, and at first login each
# provider WIPES custom and re-clones the defaults unless custom/override is
# already true. Clone this box's defaults up front so the writes below survive.
clone_shortcut_defaults() {
    local provider="$1" prop value type
    if [ "$(xfconf-query -c xfce4-keyboard-shortcuts -p "/${provider}/custom/override" 2>/dev/null)" = "true" ]; then
        return
    fi
    xfconf-query -c xfce4-keyboard-shortcuts -p "/${provider}/default" -l | while IFS= read -r prop; do
        value=$(xfconf-query -c xfce4-keyboard-shortcuts -p "${prop}")
        case "${prop}" in
            */startup-notify) type=bool ;;
            *) type=string ;;
        esac
        xfconf-query -c xfce4-keyboard-shortcuts -p "/${provider}/custom/${prop#/"${provider}"/default/}" \
            --create --type "${type}" --set "${value}"
    done
    xfconf-query -c xfce4-keyboard-shortcuts -p "/${provider}/custom/override" --create --type bool --set true
}

# If the user is logged into a desktop session, kill the panel and restore at the end
if [ -n "${DISPLAY}" ]; then
    xfce4-panel --quit 2>/dev/null || true
fi

clone_shortcut_defaults commands
clone_shortcut_defaults xfwm4

# Application super-key (Windows key) shortcuts
# ghostty is skipped on 22.04 (GTK4 too old); fall back to the stock terminal
terminal=$(command -v ghostty >/dev/null && echo ghostty || echo xfce4-terminal)
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>1" --create --type string --set "${terminal}"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>2" --create --type string --set "google-chrome"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Alt>F2" --create --type string --set "xfce4-appfinder"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Alt>F3" --create --type string --set "xfrun4"

# Print screen application and cursor highlight keyboard shortcuts
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/Print" --create --type string --set "flameshot gui"
xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/<Super>space" --create --type string --set "xfce4-find-cursor"

# Workspace switch, send-to-workspace (replacing the stock window-nudge
# chords), and move-to-monitor (xfwm4 4.18+, inert on 22.04). The removals
# retire the send-to-workspace chord this scheme previously used: xfwm4 keeps
# one key per action, so a stale twin can win over the binding set here.
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Alt>Left" --create --type string --set "left_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Alt>Right" --create --type string --set "right_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Shift><Alt>Left" --create --type string --set "move_window_left_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Shift><Alt>Right" --create --type string --set "move_window_right_workspace_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Left" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Shift><Super>Right" -r 2>/dev/null || true
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Super>Left" --create --type string --set "move_window_to_monitor_left_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Super>Right" --create --type string --set "move_window_to_monitor_right_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Super>Up" --create --type string --set "move_window_to_monitor_up_key"
xfconf-query -c xfce4-keyboard-shortcuts -p "/xfwm4/custom/<Primary><Super>Down" --create --type string --set "move_window_to_monitor_down_key"

# Theme and desktop preferences
xfconf-query -n -c xfwm4 -p "/general/workspace_count" --set 4 --type int
xfconf-query -n -c xfwm4 -p "/general/cycle_workspaces" --set true --type bool
xfconf-query -n -c xfwm4 -p "/general/wrap_cycle" --set false --type bool
# no workspace switch on mouse-wheel scroll over the desktop
xfconf-query -n -c xfwm4 -p "/general/scroll_workspaces" --set false --type bool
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

# Lock screen after 60 min idle instead of xfce4-screensaver's 5-min default
xfconf-query -n -c xfce4-screensaver -p "/saver/idle-activation/delay" --set 60 --type int

# Flush first: exiting tears down the private bus and kills xfconfd mid-write.
if [ -n "${_XFCE4_CONFIGURE_PRIVATE_BUS:-}" ]; then
    wait_for_xfconf_flush 0.2 30
fi

if [ -n "${DISPLAY}" ]; then
    xfce4-panel &
fi

