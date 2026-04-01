#!/bin/bash
set -e

: "${DOMAIN_NAME:?DOMAIN_NAME not set}"

CRT="/etc/ssl/certs/inception.crt"
KEY="/etc/ssl/private/inception.key"

mkdir -p /etc/ssl/private

if [ ! -f "$CRT" ] || [ ! -f "$KEY" ]; then
	echo "[nginx] Generating self-signed certificate..."
	openssl req -x509 -nodes -newkey rsa:2048 \
		-keyout "$KEY" \
		-out "$CRT" \
		-days 365 \
		-subj "/CN=${DOMAIN_NAME}"
fi

echo "[nginx] Starting nginx..."
exec "$@"
