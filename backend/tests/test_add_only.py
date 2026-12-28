"""SR-18 and SR-13: evidence can be added, never changed, and a reading is stored once."""

import psycopg
import pytest

from app import db
from tests.made_up_data import COPPER_FINCH, JUNIPER_OAK, add_reading


@pytest.mark.parametrize("table", ["readings", "audit_events"])
@pytest.mark.parametrize("command", ["UPDATE chilltrace.{} SET chain_id = chain_id", "DELETE FROM chilltrace.{}", "TRUNCATE chilltrace.{}"])
def test_evidence_cannot_be_changed_or_deleted(conn, table, command):
    with pytest.raises(psycopg.errors.InsufficientPrivilege), db.for_chain(conn, COPPER_FINCH):
        conn.execute(psycopg.sql.SQL(command).format(psycopg.sql.Identifier(table)))


def test_the_same_reading_is_only_stored_once(conn):
    with db.for_chain(conn, COPPER_FINCH):
        counter = add_reading(conn, COPPER_FINCH)
    with pytest.raises(psycopg.errors.UniqueViolation), db.for_chain(conn, COPPER_FINCH):
        add_reading(conn, COPPER_FINCH, counter=counter, temperature_c=3)


@pytest.mark.parametrize("column", ["signed_message", "signature"])
def test_an_oversized_reading_is_refused(conn, column):
    with pytest.raises(psycopg.errors.CheckViolation), db.for_chain(conn, COPPER_FINCH):
        add_reading(conn, COPPER_FINCH, **{column: b"x" * 2000})


def test_the_received_time_cannot_be_chosen(conn):
    with pytest.raises(psycopg.errors.InsufficientPrivilege), db.for_chain(conn, COPPER_FINCH):
        conn.execute("INSERT INTO chilltrace.readings (received_at) VALUES (now())")


AUDIT = "INSERT INTO chilltrace.audit_events (chain_id, actor, event, result) VALUES (%s, 'test', 'test', 'refused')"


def test_audit_entries_can_be_added_but_not_read(conn):
    with db.for_chain(conn, COPPER_FINCH):
        conn.execute(AUDIT, (COPPER_FINCH,))
        conn.execute(AUDIT, (None,))
    with pytest.raises(psycopg.errors.InsufficientPrivilege), db.for_chain(conn, COPPER_FINCH):
        conn.execute("SELECT * FROM chilltrace.audit_events")


def test_an_audit_entry_cannot_blame_the_other_chain(conn):
    with pytest.raises(psycopg.errors.InsufficientPrivilege), db.for_chain(conn, COPPER_FINCH):
        conn.execute(AUDIT, (JUNIPER_OAK,))
