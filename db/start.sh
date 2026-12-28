#!/bin/sh
# Starts Postgres with encryption on. Postgres refuses a key that other users can read,
# so it gets its own private copy, held in memory only.
set -eu
umask 077
cp -f /run/secrets/db_tls_key /tmp/db_tls_key
exec docker-entrypoint.sh postgres \
  -c ssl=on \
  -c ssl_cert_file=/run/secrets/db_tls_cert \
  -c ssl_key_file=/tmp/db_tls_key \
  -c ssl_min_protocol_version=TLSv1.3 \
  -c hba_file=/etc/chilltrace/pg_hba.conf
