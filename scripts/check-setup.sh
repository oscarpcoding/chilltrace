#!/usr/bin/env bash
# Checks the set-up itself. Run it while the app is up. Fails if any check fails.
set -uo pipefail
cd "$(dirname "$0")/.."

failed=0
pass() { echo "pass: $1"; }
fail() { echo "FAIL: $1"; failed=1; }

# --- Pinning (SR-36): exact fingerprints only, because a tag can be moved.
unpinned=$(grep -nE '^[[:space:]]*(-[[:space:]]+)?uses:' .github/workflows/*.yml | grep -vE '@[0-9a-f]{40}([[:space:]]|$)')
[ -z "$unpinned" ] && pass "pipeline steps are pinned" || fail "pipeline step not pinned: $unpinned"

# In a Dockerfile, FROM may also name an earlier stage of the same file.
unpinned=$(awk 'FNR==1 { split("", stage) } toupper($1)=="FROM" { if (!($2 in stage) && $2 !~ /@sha256:[0-9a-f]+$/) print FILENAME": "$2; stage[$4]=1 }' */Dockerfile)
[ -z "$unpinned" ] && pass "base images are pinned" || fail "base image not pinned: $unpinned"

# Images we build ourselves are tagged :local and never downloaded.
unpinned=$(grep -nE '^[[:space:]]*image:' compose.yaml | grep -vE '@sha256:[0-9a-f]{64}$|:local$')
[ -z "$unpinned" ] && pass "Compose images are pinned" || fail "Compose image not pinned: $unpinned"

unpinned=$(grep -nE '^[A-Z]+_IMAGE=' scripts/scan.sh | grep -vE '@sha256:[0-9a-f]{64}$')
[ -z "$unpinned" ] && pass "scanner images are pinned" || fail "scanner image not pinned: $unpinned"

# --- Running containers.
for service in db backend front; do
  id=$(docker compose ps -q "$service")
  if [ -z "$id" ]; then fail "$service is not running"; continue; fi

  uid=$(docker compose exec -T "$service" id -u)
  { [ -n "$uid" ] && [ "$uid" != 0 ]; } && pass "$service does not run as root" || fail "$service runs as root"

  limits=$(docker inspect -f '{{.HostConfig.ReadonlyRootfs}} {{.HostConfig.Privileged}} {{.HostConfig.CapDrop}} {{.HostConfig.SecurityOpt}}' "$id")
  [ "$limits" = "true false [ALL] [no-new-privileges:true]" ] && pass "$service has restricted rights" || fail "$service rights: $limits"
done

# --- Network: only the front door has an open port, and it listens on this machine only.
for service in db backend; do
  open=$(docker inspect -f '{{range $port, $bind := .NetworkSettings.Ports}}{{range $bind}}{{.HostIp}} {{end}}{{end}}' $(docker compose ps -q $service))
  [ -z "${open// /}" ] && pass "$service has no open port" || fail "$service is open on: $open"
done

open=$(docker inspect -f '{{range $port, $bind := .NetworkSettings.Ports}}{{range $bind}}{{.HostIp}} {{end}}{{end}}' $(docker compose ps -q front))
[ "$open" = "127.0.0.1 " ] && pass "the front door listens on this machine only" || fail "the front door is open on: $open"

# Every network rule the running database loaded must be limited to the database's own network.
rules=$(docker compose exec -T db awk '$1 ~ /^host/ {print $5 == "" ? "?" : $4}' /etc/chilltrace/pg_hba.conf | sort -u | tr -d '\r')
[ "$rules" = samenet ] && pass "the database only accepts its own network" || fail "the database accepts connections from: $rules"

docker compose exec -T db migrate.sh --check >/dev/null 2>&1 \
  && pass "the database has every migration" || fail "a database migration is missing or was edited: see docker compose exec db migrate.sh --check"

# Tries a real connection. "blocked" only counts if the same command can reach something it should.
reach() { # reach <service> <host> <port>
  docker compose exec -T "$1" python -c 'import socket, sys
try:
    socket.create_connection((sys.argv[1], int(sys.argv[2])), 3)
    print("reached")
except OSError:
    print("blocked")' "$2" "$3" 2>/dev/null
}
[ "$(reach backend db 5432) $(reach backend 1.1.1.1 443)" = "reached blocked" ] \
  && pass "the back-end can't reach the internet" || fail "the back-end can reach the internet, or the check is broken"
# Names can carry data out too: a lookup of <stolen-data>.example.com reaches whoever owns it.
[ "$(reach backend db 5432) $(reach backend example.com 443)" = "reached blocked" ] && ! docker compose exec -T backend getent hosts example.com >/dev/null 2>&1 \
  && pass "the back-end can't look up internet names" || fail "the back-end can look up internet names, or the check is broken"
db_address=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $(docker compose ps -q db))
[ "$(reach front backend 8000) $(reach front "$db_address" 5432)" = "reached blocked" ] \
  && pass "the front door can't reach the database" || fail "the front door can reach the database, or the check is broken"

docker run --rm --network none --read-only --cap-drop ALL --security-opt no-new-privileges:true -w /srv \
  -v "$PWD/front/test_forward.py:/srv/test_forward.py:ro" chilltrace-front:local python -m unittest -q test_forward >/dev/null 2>&1 \
  && pass "the front door drops silent and slow connections" || fail "the front door's tests fail"

# --- Secrets: each service gets only what it needs, and none is built into the image.
[ "$(docker compose exec -T backend ls /run/secrets | tr -d '\r' | xargs)" = "db_app_password db_ca_cert" ] \
  && pass "the back-end can't see the owner's password or the database's key" || fail "the back-end has the wrong secrets"

[ -z "$(docker compose exec -T front ls /run/secrets 2>/dev/null)" ] && pass "the front door holds no secrets" || fail "the front door has a secret"

extra=$(docker run --rm --network none --entrypoint sh chilltrace-backend:local -c 'ls -A /srv; ls /srv/.venv/bin /usr/local/bin | grep -E "^(pytest|uv|pip)[0-9.]*$"' | grep -vxE 'app|\.venv')
[ -z "$extra" ] && pass "the shipped image holds only the app" || fail "unexpected in the image: $extra"

exit "$failed"
