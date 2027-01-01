#!/bin/sh
# nginx.conf needs a certificate and a key. When neither is mounted, create a
# self-signed pair at start, so that each container has a key of its own.
set -eu

dir=/etc/nginx/ssl

if [ -e "$dir/cert.pem" ] || [ -e "$dir/key.pem" ]; then
    exit 0
fi

if [ ! -w "$dir" ]; then
    echo "$0: $dir is read-only and holds no cert.pem and key.pem" >&2
    exit 0
fi

umask 077
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout "$dir/key.pem" \
    -out "$dir/cert.pem" \
    -subj "/CN=localhost/O=Moodle Docker/C=DE" 2>/dev/null
echo "$0: created a self-signed certificate; mount your own for production"
