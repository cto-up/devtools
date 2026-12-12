#!/bin/sh
# Creates infra/dev/certs: Mailpit's self-signed localhost certificate and
# ca-bundle.pem, the public roots plus it. Keeps a certificate still valid for
# 30 days. Run through `make dev-mail-cert`.
set -eu
cd "$(dirname "$0")/.."
dir=infra/dev/certs
mkdir -p "$dir"

if [ ! -s "$dir/mailpit.key" ] || ! openssl x509 -checkend 2592000 -noout -in "$dir/mailpit.crt" >/dev/null 2>&1; then
  openssl req -x509 -newkey rsa:2048 -nodes -days 825 -subj "/CN=localhost" \
    -addext "subjectAltName=DNS:localhost,IP:127.0.0.1" \
    -addext "extendedKeyUsage=serverAuth" \
    -keyout "$dir/mailpit.key" -out "$dir/mailpit.crt" 2>/dev/null
  echo "✅  Created Mailpit's certificate in $dir"
fi

for roots in /etc/ssl/cert.pem /etc/ssl/certs/ca-certificates.crt /etc/pki/tls/certs/ca-bundle.crt; do
  if [ -s "$roots" ]; then
    cat "$roots" "$dir/mailpit.crt" > "$dir/ca-bundle.pem"
    exit 0
  fi
done
echo "❌  no system certificate bundle found: the backend cannot trust Mailpit" >&2
exit 1
