#!/bin/sh
# Runs once, when the database is first created, after the logins exist.
set -eu
migrate.sh
