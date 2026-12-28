#!/usr/bin/env bash
# Runs the back-end's tests on their own throwaway database, so your local data isn't touched.
# Anything after the command goes to pytest, such as: scripts/test.sh -k chain
set -euo pipefail
cd "$(dirname "$0")/.."

test_stack() { docker compose --progress quiet -p chilltrace-test "$@"; }
# Only ever removes the chilltrace-test containers and data.
clean_up() { test_stack --profile test down --volumes --remove-orphans >/dev/null 2>&1 || true; }
trap clean_up EXIT
clean_up

test_stack up --build --wait --wait-timeout 90 db >/dev/null || { test_stack logs --tail 30 db; exit 1; }
as_owner() { test_stack exec -T db sh -c 'PGPASSWORD=$(cat /run/secrets/db_owner_password) exec psql -X -q -At -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'; }
as_owner < db/seed-test.sql

# Running the migrations again must change nothing.
again=$(test_stack exec -T db migrate.sh)
[ -z "$(echo "$again" | grep -v 'already applied$')" ] || { echo "FAIL: migrations ran twice: $again" >&2; exit 1; }

# The tables' owner can't log in, so the tests below can't act as it. With no chain set, it
# must see nothing either.
seen=$(echo 'SET ROLE chilltrace_tables; SELECT count(*) FROM chilltrace.chains;' | as_owner)
[ "$seen" = 0 ] || { echo "FAIL: the tables' owner sees $seen chains" >&2; exit 1; }

# A new table must have forced chain rules, and belong to the role that isn't an administrator.
unprotected=$(as_owner <<'EOSQL'
SELECT relname FROM pg_class
WHERE relnamespace = 'chilltrace'::regnamespace AND relkind IN ('r', 'p', 'v', 'm', 'f')
  AND NOT (relkind IN ('r', 'p') AND relrowsecurity AND relforcerowsecurity
           AND relowner = 'chilltrace_tables'::regrole);
EOSQL
)
[ -z "$unprotected" ] || { echo "FAIL: no forced chain rule on: $unprotected" >&2; exit 1; }
echo "migrations and table rules: passed"

test_stack run --build --rm -T tests pytest "$@"
