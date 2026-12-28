"""Database access."""

import logging

import psycopg

from app.config import Settings

log = logging.getLogger("chilltrace")


def connect(settings: Settings) -> psycopg.Connection:
    return psycopg.connect(
        host=settings.db_host,
        dbname=settings.db_name,
        user=settings.db_user,
        password=settings.db_password,
        connect_timeout=3,
        # Encrypted, and only to the database we expect. Fixed here, not a setting, so no
        # environment can switch it off.
        sslmode="verify-full",
        sslrootcert=settings.db_ca_file,
        ssl_min_protocol_version="TLSv1.3",
    )


def is_ready(settings: Settings) -> bool:
    try:
        with connect(settings) as conn:
            conn.execute("SELECT 1")
        return True
    except psycopg.Error as error:
        # The type only: a database error's text can include addresses and login names.
        log.error("database check failed type=%s", type(error).__name__)
        return False
