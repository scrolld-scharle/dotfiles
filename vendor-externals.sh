#!/usr/bin/env bash

# Strict mode: exit on error, error on unset variables, fail pipelines if any
# stage fails. -E lets the ERR trap fire inside functions too.
set -Eeuo pipefail
trap 'echo "Error: unexpected failure at line ${LINENO} (exit $?)" >&2' ERR

DEPENDENCIES=(curl tar)
SCRIPT_NAME=$(basename "${0}")
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENDOR_DIR="${REPO_DIR}/vendor"
ARCHIVE="${REPO_DIR}/vendor.tar.gz"

# The externals that carry a file:// offline fallback in .chezmoiexternal.toml.
# Keep these in sync with that file.
CHROME_URL="https://raw.githubusercontent.com/corbindavenport/just-the-browser/refs/heads/main/chrome/managed_policies.json"
GDB_URL="https://raw.githubusercontent.com/cyrus-and/gdb-dashboard/master/.gdbinit"
FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
STARSHIP_AARCH64_URL="https://github.com/starship/starship/releases/latest/download/starship-aarch64-unknown-linux-musl.tar.gz"
STARSHIP_X86_64_URL="https://github.com/starship/starship/releases/latest/download/starship-x86_64-unknown-linux-musl.tar.gz"
GOOGLE_KEY_URL="https://dl-ssl.google.com/linux/linux_signing_key.pub"

function usage() {
    cat <<EOM

Retrieve the vendored copies of chezmoi's offline-capable externals into
vendor/<platform>/ and pack them into an archive with vendor/ as its top level.
Extract that archive into the chezmoi source dir on an offline machine so the
file:// fallbacks in .chezmoiexternal.toml resolve. Fetches every supported
platform by default.

usage: ${SCRIPT_NAME} [options]

options:
    --no-linux    Skip the Linux external set
    --no-macos    Skip the macOS external set
    --dry-run     Print what would be fetched; download nothing, write nothing
    -h|--help     Show this help message

output:
    ${VENDOR_DIR}/{linux,macos}/
    ${ARCHIVE}

dependencies: ${DEPENDENCIES[*]}

examples:
    ${SCRIPT_NAME}
    ${SCRIPT_NAME} --no-macos
    ${SCRIPT_NAME} --dry-run

EOM
    exit 1
}

# Each manifest emits "<url> <dest-filename>" lines for one platform. macOS pulls
# only the Chrome policy; Linux adds gdb-dashboard, the Nerd Font, and starship.
function linux_manifest() {
    printf '%s chrome-managed-policies.json\n' "${CHROME_URL}"
    printf '%s google-linux-signing-key.pub\n' "${GOOGLE_KEY_URL}"
    printf '%s gdbinit\n' "${GDB_URL}"
    printf '%s JetBrainsMono.zip\n' "${FONT_URL}"
    # starship is arch-specific; vendor both Linux arches so any target resolves.
    printf '%s starship-aarch64-unknown-linux-musl.tar.gz\n' "${STARSHIP_AARCH64_URL}"
    printf '%s starship-x86_64-unknown-linux-musl.tar.gz\n' "${STARSHIP_X86_64_URL}"
}

function macos_manifest() {
    printf '%s chrome-managed-policies.json\n' "${CHROME_URL}"
}

function fetch_platform() {
    local platform="$1" dry_run="$2"
    local dest_dir="${VENDOR_DIR}/${platform}"
    [[ "${dry_run}" == true ]] || mkdir -p "${dest_dir}"

    local url dest
    while read -r url dest; do
        [[ -n "${url}" ]] || continue
        if [[ "${dry_run}" == true ]]; then
            printf '  vendor/%s/%s <- %s\n' "${platform}" "${dest}" "${url}"
        else
            echo "  ${platform}/${dest}"
            curl -fsSL --retry 3 -o "${dest_dir}/${dest}" "${url}"
        fi
    done < <("${platform}_manifest")
}

function exit_on_missing_tools() {
    for cmd in "$@"; do
        if command -v "${cmd}" &>/dev/null; then
            continue
        fi
        printf "Error: required tool '%s' is not installed or not in PATH\n" "${cmd}" >&2
        exit 1
    done
}

function main() {
    local do_linux=true do_macos=true dry_run=false

    while [[ $# -gt 0 ]]; do
        case $1 in
        --no-linux) do_linux=false ;;
        --no-macos) do_macos=false ;;
        --dry-run) dry_run=true ;;
        -h | --help) usage ;;
        *) echo "Error: unknown option '$1'" >&2; usage ;;
        esac
        shift
    done

    if [[ "${do_linux}" == false && "${do_macos}" == false ]]; then
        echo "Error: nothing to do -- both platforms disabled" >&2
        usage
    fi

    if [[ "${dry_run}" == true ]]; then
        echo "dry run -- would fetch into ${VENDOR_DIR} and pack ${ARCHIVE}:"
    else
        exit_on_missing_tools "${DEPENDENCIES[@]}"
        rm -rf "${VENDOR_DIR}"
    fi

    if [[ "${do_linux}" == true ]]; then
        [[ "${dry_run}" == true ]] || echo "fetching linux externals"
        fetch_platform linux "${dry_run}"
    fi
    if [[ "${do_macos}" == true ]]; then
        [[ "${dry_run}" == true ]] || echo "fetching macos externals"
        fetch_platform macos "${dry_run}"
    fi

    if [[ "${dry_run}" == true ]]; then
        echo "would write ${ARCHIVE}"
    else
        # Archive with vendor/ as the top-level entry. COPYFILE_DISABLE stops
        # macOS tar from injecting AppleDouble ._ files; a no-op elsewhere.
        COPYFILE_DISABLE=1 tar -czf "${ARCHIVE}" -C "${REPO_DIR}" vendor
        echo "wrote ${ARCHIVE}"
    fi
}

# Guard clause - only execute main if script is run directly.
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
    exit 0
fi
