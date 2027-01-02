#!/bin/sh
# nginx.conf needs a certificate and a key. When neither is mounted, create a
# self-signed pair at start, so that each container has a key of its own.
set -eu

dir=/etc/nginx/ssl

if [ -e "$dir/cert.pem" ] || [ -e "$dir/key.pem" ]; then
    exit 0
fi

# Without a pair, nginx names the missing file and stops. This message says why
# there is none, for example because the mount is empty and read-only.
umask 077
if ! log=$(openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout "$dir/key.pem" \
    -out "$dir/cert.pem" \
    -subj "/CN=localhost/O=Moodle Docker/C=DE" 2>&1); then
    rm -f "$dir/key.pem" "$dir/cert.pem"
    echo "$0: $dir holds no cert.pem and key.pem, and creating them failed: $log" >&2
    exit 0
fi
echo "$0: created a self-signed certificate; mount your own for production"
