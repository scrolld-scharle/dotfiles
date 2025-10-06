#!/bin/bash

#
# Restore relevant user data from encrypted tarballs on cells.tr.io
#

set -eu

# Propagate any failure in a pipeline as the exit status
set -o pipefail

function usage()
{
    echo "Restore backups of local user data

    Usage:
      $(basename $0) [OPTIONS]

      -h, --help        Display this help
      -p, --preserve    Preserve tmpdir
    "
}

preserve=0

tmpdir=$(mktemp -d)

function cleanup()
{
    if [ ${preserve} -eq 0 ]; then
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
        -p|--preserve)
            preserve=1
            echo "Preserving ${tmpdir}"
            break
            ;;
        *)
            echo "Unknown argument: $arg"
            exit 1
            ;;
    esac
    shift
done

# Install RED CA certificates to system and to Chrome
wget -P /tmp -r certs.tr.io || true
if [ -d /tmp/certs.tr.io ]; then
    cd /tmp/certs.tr.io

    sudo mkdir -p /usr/local/share/ca-certificates/tr.io
    sudo cp -p *.crt /usr/local/share/ca-certificates/
    sudo update-ca-certificates

    # Install CA as trusted to issue SSL (server and client),
    # email (server), and code-signing (server) certificates
    # See certutil -H under -E for other trustargs designations
    for c in $(ls *.crt); do

        # The certificate requires a nickname, and while chrome
        # extracts it for us, it has to be done manually for certutil
        name=$(openssl x509 -noout -issuer -in $c \
                -nameopt sep_multiline | grep CN= | cut -d '=' -f 2)

        certutil -d ~/.pki/nssdb -A -t TC,C,C -n "$name" -i $c || true
    done

    # List the added certs
    certutil -d ~/.pki/nssdb -L
    cd -
fi

echo "Authorizing cells client..."
./cec/login.expect

# Get the latest
backup=$(./cec/cec ls personal-files/backup/ --raw | tail -n -1)

echo "./cec/cec scp cells:${backup} ${tmpdir}/"
./cec/cec scp cells://${backup} ${tmpdir}/

IFS= read -r -s -p 'Enter Decryption Passphrase: ' pw
echo

cd ${tmpdir}/$(basename ${backup})

for enc in $(ls *.enc); do
    tarfile=${enc%.*}

    # Decrypt with passphrase
    echo ${pw} | gpg --batch --yes --passphrase-fd 0 --decrypt -o ${tarfile} ${enc} 2>&1 >/dev/null

    # Remove original
    rm -f ${enc}

    # XZ decompress, all files and dirs are rooted at ${HOME}
    tar -C ${HOME} -xvpf ${tarfile}
done

cd -

# Clone composure bash scripts
(cd ~/.local && rm -rf composure && git clone git@gitlab.lpl.us:scharle/composure.git)

# Configure automounts
if [ ! -e /etc/auto.import ]; then
    sudo mkdir -p /import
    sudo bash -c "echo '/import /etc/auto.import uid=1000,gid=1000,--timeout=30,--ghost' >> /etc/auto.master"
    sudo bash -c "cat >| /etc/auto.import" << EOF
cylon -fstype=fuse,rw,nodev,noatime,allow_other,IdentityFile=/root/.ssh/scharle.red.id_rsa :sshfs\#scharle@cylon.lpl.ca\:/home/
software -fstype=fuse,rw,nodev,noatime,allow_other,IdentityFile=/root/.ssh/scharle.red.id_rsa :sshfs\#scharle@cylon.lpl.ca\:/home/_Public/_Software
EOF

    sudo mkdir -p /root/.ssh

    if [ -f ${HOME}/.ssh/id_rsa ]; then
        sudo cp -prf ${HOME}/.ssh/id_rsa /root/.ssh/scharle.red.id_rsa
        sudo chmod 600 /root/.ssh/scharle.red.id_rsa
        sudo ssh-keygen -p -f /root/.ssh/scharle.red.id_rsa

        sudo bash -c "cat >| /root/.ssh/config" << EOF
# This defeats MITM detection, but makes auto sshfs mounts easier
UserKnownHostsFile=/dev/null
StrictHostKeyChecking=no
EOF

        sudo service autofs restart
    fi
fi

# Setup Visual Studio Code extensions
./cec/cec scp cells://personal-files/vscodeplugins ${tmpdir}/
for v in $(ls ${tmpdir}/vscodeplugins); do echo $v; code --install-extension ${tmpdir}/vscodeplugins/${v}; done

# Obtain a curated collection of wallpapers
mkdir -p ${HOME}/Pictures/wallpapers
./cec/cec scp cells://personal-files/wallpapers/ ${HOME}/Pictures/wallpapers

