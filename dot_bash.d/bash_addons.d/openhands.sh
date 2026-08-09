#
# OpenHands -> Claude subscription, via the local auth proxy.
#
# Wraps the `openhands` binary so it talks to a containerized proxy that holds
# the subscription OAuth token, instead of a metered Anthropic API key. The
# container is started lazily on first use.
#
# Install (chezmoi runs in symlink mode here, so write to the SOURCE and apply;
# `chezmoi add` is for importing an existing target file and is not what you want):
#   cp shell/openhands.sh ~/.local/share/chezmoi/dot_bash.d/bash_addons.d/
#   chezmoi apply
#
# Requires ~/.bash.d/bash_addons to load addons with a glob + [[ -f ]] rather
# than `find -type f` — under symlink mode every addon is a symlink, which
# `find -type f` never matches. See README ("Shell wrapper").
#
# Config (not tracked by chezmoi): ~/.config/openhands-claude-proxy/env
# Proxy source:                    ~/workspace/openhands-claude-proxy
#

_OH_PROXY_DIR="$HOME/workspace/openhands-claude-proxy"
_OH_PROXY_ENV="$HOME/.config/openhands-claude-proxy/env"
_OH_PROXY_URL="http://127.0.0.1:8787"

# Re-assert the paths inside every function. These are plain (non-exported)
# shell variables, so they do not survive into environments that carry the
# function definitions across without the surrounding variables — a restored
# shell snapshot, `declare -f` reuse, an `env -i` invocation. When that happens
# the assignments above are simply absent and every path collapses to "/",
# producing `docker compose -f /compose.yaml`. Defaulting here makes each
# function correct on its own.
_oh_defaults() {
    : "${_OH_PROXY_DIR:=$HOME/workspace/openhands-claude-proxy}"
    : "${_OH_PROXY_ENV:=$HOME/.config/openhands-claude-proxy/env}"
    : "${_OH_PROXY_URL:=http://127.0.0.1:8787}"
}

openhands() {
    local _oh_sub=""
    _oh_defaults

    # Subcommands with their own argument parsers don't accept the top-level
    # env-override flag at all.
    case "${1-}" in
        cloud|serve|web|view|mcp|login|logout|-h|--help|-v|--version)
            command openhands "$@"
            return
            ;;
        acp)
            # `acp` declares --override-with-envs on its own subparser, and
            # argparse lets that subparser's default (False) clobber a value
            # parsed earlier. Verified: `--override-with-envs acp` -> False,
            # `acp --override-with-envs` -> True. So the flag must trail the
            # subcommand here, and lead everywhere else.
            _oh_sub="acp"
            shift
            ;;
    esac

    if [[ ! -r "$_OH_PROXY_ENV" ]]; then
        printf 'openhands: missing %s\n' "$_OH_PROXY_ENV" >&2
        return 1
    fi
    # shellcheck source=/dev/null
    source "$_OH_PROXY_ENV"

    if [[ -z "${OPENHANDS_PROXY_KEY:-}" ]]; then
        printf 'openhands: OPENHANDS_PROXY_KEY is unset in %s\n' "$_OH_PROXY_ENV" >&2
        return 1
    fi

    if ! curl -fsS --max-time 1 "$_OH_PROXY_URL/healthz" >/dev/null 2>&1; then
        printf 'openhands: starting claude-auth-proxy...\n' >&2
        if ! docker compose -f "$_OH_PROXY_DIR/compose.yaml" up -d --wait; then
            printf 'openhands: auth proxy failed to start (is Docker running?)\n' >&2
            return 1
        fi
    fi

    LLM_BASE_URL="$_OH_PROXY_URL" \
    LLM_API_KEY="$OPENHANDS_PROXY_KEY" \
    LLM_MODEL="${OPENHANDS_MODEL:-anthropic/claude-sonnet-5}" \
    command openhands ${_oh_sub:+"$_oh_sub"} --override-with-envs "$@"
}

# Stop the proxy container.
openhands-proxy-stop() {
    _oh_defaults
    docker compose -f "$_OH_PROXY_DIR/compose.yaml" down
}

# Start the proxy container without launching OpenHands.
openhands-proxy-start() {
    _oh_defaults
    [[ -r "$_OH_PROXY_ENV" ]] && source "$_OH_PROXY_ENV"
    docker compose -f "$_OH_PROXY_DIR/compose.yaml" up -d --wait
}

# Show proxy status.
openhands-proxy-status() {
    _oh_defaults
    docker compose -f "$_OH_PROXY_DIR/compose.yaml" ps
    curl -sS --max-time 3 -w ' (HTTP %{http_code})\n' "$_OH_PROXY_URL/healthz" \
        || echo "proxy not reachable at $_OH_PROXY_URL"
}

# Tail proxy logs (status/latency/token counts only; never request bodies).
openhands-proxy-logs() {
    _oh_defaults
    docker compose -f "$_OH_PROXY_DIR/compose.yaml" logs -f "$@"
}
