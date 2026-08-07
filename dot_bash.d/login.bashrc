#
# Custom bash configuration for login shells
#

# Set up the Homebrew environment (PATH, HOMEBREW_PREFIX, MANPATH, INFOPATH,
# ...) once at login; child shells inherit it. brew is not yet on PATH here, so
# invoke it by absolute path. The -x checks make this a no-op on systems
# without Homebrew (e.g. Ubuntu), and the HOMEBREW_PREFIX guard avoids
# re-prepending PATH in nested login shells.
if [[ -z ${HOMEBREW_PREFIX-} ]]; then
    for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [[ -x ${_brew} ]]; then
            eval "$("${_brew}" shellenv)"
            break
        fi
    done
    unset _brew
fi
