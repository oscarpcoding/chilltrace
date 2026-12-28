#!/bin/sh
# Runs once, when the database is first created.
# The back-end gets its own limited login. Postgres administrators ignore row-level
# security, so using one for the app would switch off chain separation (SR-20).
set -eu

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'EOSQL'
-- If a command below fails, don't write its text (and the password) to the log.
SET log_min_error_statement = panic;
\set app_password `cat /run/secrets/db_app_password`

CREATE ROLE chilltrace_app LOGIN PASSWORD :'app_password'
  NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS NOINHERIT;

REVOKE ALL ON DATABASE chilltrace FROM PUBLIC;
REVOKE ALL ON DATABASE postgres FROM PUBLIC;
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT CONNECT ON DATABASE chilltrace TO chilltrace_app;
EOSQL
