#!/bin/bash

#
# Preserve relevant user data in encrypted tarballs on cells.tr.io
#

set -eu

# Propagate any failure in a pipeline as the exit status
set -o pipefail

function usage()
{
    echo "Create backups of local user data and optionally upload to cells server

    Usage:
      $(basename $0) [OPTIONS]

      -h, --help        Display this help
      -d, --dry-run     Tar and encrypt, but do not upload
    "
}

dryrun=0

datedir=$(date -I)
tmpdir=$(mktemp -d)
outdir=${tmpdir}/${datedir}

mkdir -p ${outdir}

function cleanup()
{
    if [ ${dryrun} -eq 0 ]; then
        echo "Removing ${tmpdir}"
        rm -rf $tmpdir
    fi
}

trap cleanup EXIT

while [[ $# -gt 0 ]]; do
    arg="$1"
    case $arg in
        -h|--help)
            usage
            exit 0
            ;;
        -d|--dry-run)
            dryrun=1
            echo "Staging dryrun in ${outdir}"
            break
            ;;
        *)
            echo "Unknown argument: $arg"
            exit 1
            ;;
    esac
    shift
done

entries=(
    ".gnupg"
    ".ssh"
    ".bash/history"
    ".config/pip"
    ".local/share/Element"
    "Documents")

echo "Authorizing cells client..."
./cec/login.expect

while true; do
    IFS= read -r -s -p 'Enter Encryption Passphrase: ' pw1
    echo
    IFS= read -r -s -p 'Confirm Encryption Passphrase: ' pw2
    echo
    if [ "${pw1}" = "${pw2}" ]; then
        break
    else
        echo "Passwords do not match. Try Again"
        echo ""
    fi
done

for e in "${entries[@]}"; do
    if [ -e "${HOME}/${e}" ]; then

        sanitized=$(basename $e | tr "." "_")

        # XZ compress
        tarfile=${outdir}/${sanitized}.tar.xz

        echo "$e -> ${tarfile}"
        (cd ${HOME} && tar -cvJpf ${tarfile} $e)

        # Encrypt with passphrase
        echo ${pw1} | gpg --batch --yes --passphrase-fd 0 --symmetric -o ${tarfile}.enc ${tarfile}

        # Remove original
        rm -f ${tarfile}
    fi
done

if [ ${dryrun} -eq 0 ];then
    # Upload the encrypted files
    echo "Archiving backup to https://cells.tr.io/personal-files/backup/${datedir}"
    ./cec/cec scp ${outdir} cells://personal-files/backup/
fi
