#!/bin/bash
# Install ghostty from the mkasberg/ghostty-ubuntu .deb releases; it is not in
# apt. Pinned so a version bump is a one-line edit that re-triggers this script.
set -eu

deb_version="1.3.1-0.ppa2"   # asset filename: a dot before ppa
release_tag="1.3.1-0-ppa2"   # git tag: a dash before ppa
version="${deb_version%%-*}"  # marketing version, e.g. 1.3.1

if command -v ghostty >/dev/null && ghostty --version 2>/dev/null | grep -qw "${version}"; then
    exit 0
fi

arch="$(dpkg --print-architecture)"
version_id="$(grep -oP '^VERSION_ID="?\K[^"]+' /etc/os-release)"
url="https://github.com/mkasberg/ghostty-ubuntu/releases/download/${release_tag}/ghostty_${deb_version}_${arch}_${version_id}.deb"

deb="$(mktemp --suffix=.deb)"
trap 'rm -f "${deb}"' EXIT

# Upstream builds 24.04 and newer only; older Ubuntu 404s -- skip, don't fail.
http="$(curl -sSL -o "${deb}" -w '%{http_code}' "${url}")"
if [ "${http}" = 404 ]; then
    printf 'ghostty %s: no build for ubuntu %s/%s upstream; skipping\n' "${version}" "${version_id}" "${arch}"
    exit 0
fi
[ "${http}" = 200 ] || { printf 'ghostty download failed (HTTP %s): %s\n' "${http}" "${url}" >&2; exit 1; }

sudo nala install -y "${deb}"
