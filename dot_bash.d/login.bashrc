#
# Custom bash configuration for login shells
#

# Set up the Homebrew env once at login; child shells inherit it. brew is not on
# PATH yet, hence the absolute paths. No-op where Homebrew is absent (Ubuntu);
# the HOMEBREW_PREFIX guard keeps nested login shells from re-prepending PATH.
if [[ -z ${HOMEBREW_PREFIX-} ]]; then
    for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [[ -x ${_brew} ]]; then
            eval "$("${_brew}" shellenv)"
            break
        fi
    done
    unset _brew
fi

# At login so non-interactive login shells get it too (`ssh host 'dn ...'`).
case ":${PATH}:" in
    *":${HOME}/.local/bin:"*) ;;
    *) export PATH="${PATH}:${HOME}/.local/bin" ;;
esac
