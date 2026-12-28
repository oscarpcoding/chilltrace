"""Database access."""

import logging
from collections.abc import Iterator
from contextlib import contextmanager
from uuid import UUID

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


@contextmanager
def for_chain(conn: psycopg.Connection, chain_id: UUID) -> Iterator[None]:
    """One transaction that can only see this chain's rows. The database enforces it (SR-20).

    The chain must come from our own records, never from a request.
    """
    # Inside another transaction, the chain would stay set after this block ended.
    if conn.info.transaction_status != psycopg.pq.TransactionStatus.IDLE:
        raise RuntimeError("for_chain needs a connection with no transaction open")
    with conn.transaction():
        # "true" clears it when the transaction ends, so a reused connection starts with none.
        conn.execute("SELECT set_config('chilltrace.chain_id', %s, true)", (str(UUID(str(chain_id))),))
        yield


def is_ready(settings: Settings) -> bool:
    try:
        with connect(settings) as conn:
            conn.execute("SELECT 1")
        return True
    except psycopg.Error as error:
        # The type only: a database error's text can include addresses and login names.
        log.error("database check failed type=%s", type(error).__name__)
        return False
