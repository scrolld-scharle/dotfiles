#
# Custom bash configuration for login shells
#

# Set up the Homebrew env once at login; child shells inherit it. brew is not on
# PATH yet, hence the absolute paths. No-op where Homebrew is absent (Ubuntu);
# the HOMEBREW_PREFIX guard keeps nested login shells from re-running shellenv,
# which is the slow part. PATH ordering is handled separately below.
if [[ -z ${HOMEBREW_PREFIX-} ]]; then
    for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        if [[ -x ${_brew} ]]; then
            eval "$("${_brew}" shellenv)"
            break
        fi
    done
    unset _brew
fi

# `brew shellenv` does not prepend; it delegates to path_helper, which reads
# /etc/paths before appending /etc/paths.d/homebrew, leaving Homebrew behind
# /usr/bin -- the ordering `brew doctor` warns about. This is Homebrew's own
# suggested fix, just written against ${HOMEBREW_PREFIX} so it also covers
# Intel's /usr/local. Runs on every login shell, not just the first: nested
# ones re-run path_helper, which discards the inherited ordering.
[[ -n ${HOMEBREW_PREFIX-} ]] &&
    export PATH="${HOMEBREW_PREFIX}/bin:${HOMEBREW_PREFIX}/sbin:${PATH}"

# At login so non-interactive login shells get it too (`ssh host 'dn ...'`).
case ":${PATH}:" in
    *":${HOME}/.local/bin:"*) ;;
    *) export PATH="${PATH}:${HOME}/.local/bin" ;;
esac
