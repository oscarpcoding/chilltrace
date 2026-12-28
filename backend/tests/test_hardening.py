"""SR-35 (secure defaults, listed routes) and the groundwork for SR-20 (chain separation)."""

import psycopg
import pytest

from app import db
from app.main import SECURITY_HEADERS

# Every route the app has. Adding one means adding it here, so none is forgotten.
ROUTES = {("/health", "GET")}


def test_only_listed_routes_exist(app):
    found = {(route.path, method) for route in app.routes for method in getattr(route, "methods", None) or {"ANY"}}
    assert found == ROUTES


@pytest.mark.parametrize("path", ["/docs", "/redoc", "/openapi.json", "/debug", "/admin", "/"])
def test_api_pages_and_debug_pages_are_off(client, path):
    assert client.get(path).status_code == 404


@pytest.mark.parametrize(("method", "path"), [("GET", "/health"), ("GET", "/missing"), ("POST", "/health")])
def test_every_reply_has_the_security_headers(client, method, path):
    reply = client.request(method, path)
    assert {name: reply.headers.get(name) for name in SECURITY_HEADERS} == SECURITY_HEADERS


def test_the_database_login_is_limited(settings):
    with db.connect(settings) as conn:
        row = conn.execute(
            "SELECT rolsuper, rolcreatedb, rolcreaterole, rolreplication, rolbypassrls "
            "FROM pg_roles WHERE rolname = current_user"
        ).fetchone()
    assert row == (False, False, False, False, False)


@pytest.mark.parametrize(
    "command",
    [
        "CREATE TABLE public.not_allowed (id int)",
        "CREATE SCHEMA not_allowed",
        "CREATE ROLE not_allowed",
        "SET ROLE chilltrace_owner",
        "SELECT rolpassword FROM pg_authid",
        "SELECT pg_read_file('/etc/passwd')",
    ],
)
def test_the_database_refuses_what_the_app_does_not_need(settings, command):
    with db.connect(settings) as conn, pytest.raises(psycopg.errors.InsufficientPrivilege):
        conn.execute(command)
