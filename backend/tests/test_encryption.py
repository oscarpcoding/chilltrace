"""The database connection is encrypted, and each side refuses anything less.

There's no setting to turn this off, so it's the same in every deployment profile.
"""

import socket
from dataclasses import replace

import psycopg
import pytest

from app import db


def test_the_connection_is_encrypted(settings):
    with db.connect(settings) as conn:
        row = conn.execute("SELECT ssl, version FROM pg_stat_ssl WHERE pid = pg_backend_pid()").fetchone()
    assert row == (True, "TLSv1.3")


def test_the_database_refuses_an_unencrypted_connection(settings):
    with pytest.raises(psycopg.OperationalError, match="no encryption"):
        psycopg.connect(
            host=settings.db_host,
            dbname=settings.db_name,
            user=settings.db_user,
            password=settings.db_password,
            sslmode="disable",
            connect_timeout=3,
        )


def test_the_back_end_refuses_a_database_with_the_wrong_name(settings):
    # The right server, reached by its address. Its certificate only covers its name.
    address = socket.gethostbyname(settings.db_host)
    with pytest.raises(psycopg.OperationalError, match="certificate"):
        db.connect(replace(settings, db_host=address))


def test_the_back_end_refuses_a_certificate_it_does_not_trust(settings):
    # The usual public authorities, which didn't issue our database's certificate.
    with pytest.raises(psycopg.OperationalError, match="certificate verify failed"):
        db.connect(replace(settings, db_ca_file="/etc/ssl/certs/ca-certificates.crt"))


def test_the_owner_cannot_log_in_over_the_network(settings):
    with pytest.raises(psycopg.OperationalError, match="no pg_hba.conf entry"):
        psycopg.connect(
            host=settings.db_host,
            dbname=settings.db_name,
            user="chilltrace_owner",
            password="not-the-password",
            sslmode="require",
            connect_timeout=3,
        )
