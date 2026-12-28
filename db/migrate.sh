#!/bin/sh
# Applies each new file in db/migrations once, in order, as the database's owner.
# Runs by itself when a database is first created. For an existing one:
#   docker compose exec db migrate.sh
# With --check it changes nothing, and fails if a file is waiting or has been edited since.
set -eu
folder=/etc/chilltrace/migrations
PGPASSWORD=$(cat /run/secrets/db_owner_password)
export PGPASSWORD
sql() { psql -X -q -At -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" "$@"; }

if [ "${1:-}" != --check ]; then
  # Only the owner can see or change this list.
  sql <<'EOSQL'
SET client_min_messages = warning;
CREATE SCHEMA IF NOT EXISTS chilltrace_admin;
CREATE TABLE IF NOT EXISTS chilltrace_admin.migrations (
  name text PRIMARY KEY, sha256 text NOT NULL, applied_at timestamptz NOT NULL DEFAULT now());
EOSQL
fi

for file in "$folder"/*.sql; do
  name=$(basename "$file")
  sum=$(sha256sum "$file" | cut -d' ' -f1)
  [ "$(echo "SELECT to_regclass('chilltrace_admin.migrations') IS NULL" | sql)" = f ] || { echo "$name: waiting to be applied" >&2; exit 1; }
  applied=$(echo "SELECT sha256 FROM chilltrace_admin.migrations WHERE name = :'name'" | sql -v name="$name")
  if [ "$applied" = "$sum" ]; then
    echo "$name: already applied"
  elif [ -n "$applied" ]; then
    echo "$name: changed since it was applied. Add a new file instead." >&2
    exit 1
  elif [ "${1:-}" = --check ]; then
    echo "$name: waiting to be applied" >&2
    exit 1
  else
    # One transaction for the file and its record, so it's all applied or none of it is.
    {
      cat "$file"
      echo "INSERT INTO chilltrace_admin.migrations (name, sha256) VALUES (:'name', :'sum');"
    } | sql -1 -v name="$name" -v sum="$sum"
    echo "$name: applied"
  fi
done
