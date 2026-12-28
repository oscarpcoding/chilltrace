#!/usr/bin/env bash
# Creates random local database passwords, and the database's certificate, in secrets/,
# which git ignores.
# Never prints them, and never replaces a password that already exists.
set -euo pipefail
cd "$(dirname "$0")/.."

git check-ignore -q secrets/db_app_password || { echo "Stopped: git does not ignore secrets/" >&2; exit 1; }

mkdir -p secrets
# Only your account can open the folder. The files inside are readable so that the
# containers, which run as other users, can read the one file each is given.
chmod 700 secrets
for name in db_owner_password db_app_password; do
  if [ -s "secrets/$name" ]; then
    echo "$name: already exists, kept"
  else
    openssl rand -hex 32 | tr -d '\n' > "secrets/$name"
    echo "$name: created"
  fi
  chmod 444 "secrets/$name"
done

# The certificate lets the back-end check it's talking to our database. Replaced when it has
# less than a week left. The authority's own key is thrown away, so it can't issue another.
if openssl x509 -checkend 604800 -noout -in secrets/db_tls_cert >/dev/null 2>&1 && [ -s secrets/db_tls_key ] && [ -s secrets/db_ca_cert ]; then
  echo "database certificate: already exists, kept"
else
  work=$(mktemp -d "${TMPDIR:-/tmp}/chilltrace-cert.XXXXXX")
  trap 'rm -rf "$work"' EXIT
  new_key=(-newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes)
  openssl req -x509 "${new_key[@]}" -days 90 -subj "/CN=ChillTrace local authority" \
    -keyout "$work/ca.key" -out "$work/ca.crt" 2>/dev/null
  openssl req "${new_key[@]}" -subj "/CN=db" -keyout "$work/db.key" -out "$work/db.csr" 2>/dev/null
  printf 'subjectAltName=DNS:db\nbasicConstraints=critical,CA:FALSE\nextendedKeyUsage=serverAuth\n' > "$work/db.ext"
  openssl x509 -req -in "$work/db.csr" -CA "$work/ca.crt" -CAkey "$work/ca.key" -CAcreateserial \
    -days 90 -extfile "$work/db.ext" -out "$work/db.crt" 2>/dev/null
  rm -f secrets/db_ca_cert secrets/db_tls_cert secrets/db_tls_key
  cp "$work/ca.crt" secrets/db_ca_cert
  cp "$work/db.crt" secrets/db_tls_cert
  cp "$work/db.key" secrets/db_tls_key
  chmod 444 secrets/db_ca_cert secrets/db_tls_cert secrets/db_tls_key
  echo "database certificate: created, lasts 90 days"
fi
