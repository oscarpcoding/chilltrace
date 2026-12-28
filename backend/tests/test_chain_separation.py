"""SR-20: one chain never sees the other's data, even if a check in our code is missed.

These connect with the back-end's own login. There are no routes that read data yet, so
every test here is the "back-end check skipped" case: only the database is protecting it.
"""

from datetime import UTC, datetime, timedelta
from uuid import UUID

import psycopg
import pytest

from app import db
from tests.made_up_data import (
    COPPER_FINCH,
    CUT_OFF_PARTNERS_SENSOR,
    FRIDGE,
    JUNIPER_OAK,
    MOVED_SENSOR,
    OTHER_COPPER_FINCH_FRIDGE,
    REVOKED_SENSOR,
    SENSOR,
    add_reading,
)

CHAIN_TABLES = ["chains", "cafes", "fridges", "sensor_assignments", "readings"]


@pytest.fixture
def both_have_readings(conn):
    for chain in (COPPER_FINCH, JUNIPER_OAK):
        with db.for_chain(conn, chain):
            add_reading(conn, chain)


def chains_seen(conn, table):
    column = "id" if table == "chains" else "chain_id"
    query = psycopg.sql.SQL("SELECT DISTINCT {} FROM chilltrace.{}").format(
        psycopg.sql.Identifier(column), psycopg.sql.Identifier(table)
    )
    return {row[0] for row in conn.execute(query)}


@pytest.mark.parametrize("table", CHAIN_TABLES)
def test_each_chain_sees_only_its_own_rows_on_a_reused_connection(conn, both_have_readings, table):
    for chain in (COPPER_FINCH, JUNIPER_OAK, COPPER_FINCH):
        with db.for_chain(conn, chain):
            assert chains_seen(conn, table) == {chain}


@pytest.mark.parametrize("table", CHAIN_TABLES)
def test_no_chain_set_means_no_rows(conn, both_have_readings, table):
    assert chains_seen(conn, table) == set()


def test_the_chain_is_forgotten_after_an_error(conn):
    with pytest.raises(ZeroDivisionError), db.for_chain(conn, COPPER_FINCH):
        raise ZeroDivisionError
    assert chains_seen(conn, "chains") == set()


def test_a_chain_cannot_be_set_inside_an_open_transaction(conn):
    conn.execute("SELECT 1")
    with pytest.raises(RuntimeError), db.for_chain(conn, COPPER_FINCH):
        pass


def test_asking_for_the_other_chain_by_id_finds_nothing(conn, both_have_readings):
    with db.for_chain(conn, COPPER_FINCH):
        query = "SELECT count(*) FROM chilltrace.readings WHERE chain_id = %s OR fridge_id = %s"
        assert conn.execute(query, (JUNIPER_OAK, FRIDGE[JUNIPER_OAK])).fetchone() == (0,)


@pytest.mark.parametrize(
    "changes",
    [
        pytest.param({"chain_id": JUNIPER_OAK}, id="other chain"),
        pytest.param({"chain_id": JUNIPER_OAK, "fridge_id": FRIDGE[JUNIPER_OAK], "sensor_id": SENSOR[JUNIPER_OAK]}, id="all other chain"),
        pytest.param({"fridge_id": FRIDGE[JUNIPER_OAK]}, id="other chain's fridge"),
        pytest.param({"sensor_id": SENSOR[JUNIPER_OAK]}, id="other chain's sensor"),
        pytest.param({"fridge_id": OTHER_COPPER_FINCH_FRIDGE}, id="wrong fridge, same chain"),
        pytest.param({"fridge_id": OTHER_COPPER_FINCH_FRIDGE, "sensor_id": MOVED_SENSOR}, id="sensor no longer there"),
        pytest.param({"fridge_id": OTHER_COPPER_FINCH_FRIDGE, "sensor_id": REVOKED_SENSOR}, id="revoked sensor"),
        pytest.param({"fridge_id": OTHER_COPPER_FINCH_FRIDGE, "sensor_id": CUT_OFF_PARTNERS_SENSOR}, id="partner cut off"),
    ],
)
def test_a_reading_is_only_stored_where_its_sensor_is(conn, changes):
    with pytest.raises(psycopg.errors.InsufficientPrivilege, match="row-level security"), db.for_chain(conn, COPPER_FINCH):
        add_reading(conn, COPPER_FINCH, **changes)


def test_the_sensor_register_cannot_be_browsed(conn):
    for table in ("sensors", "partners"):
        with pytest.raises(psycopg.errors.InsufficientPrivilege), conn.transaction():
            conn.execute(psycopg.sql.SQL("SELECT * FROM chilltrace.{}").format(psycopg.sql.Identifier(table)))


def test_one_sensor_can_be_looked_up_before_its_chain_is_known(conn):
    def find(sensor):
        query = "SELECT revoked, partner_active, chain_id, fridge_id FROM chilltrace.find_sensor(%s)"
        return conn.execute(query, (sensor,)).fetchall()

    assert find(SENSOR[JUNIPER_OAK]) == [(False, True, JUNIPER_OAK, FRIDGE[JUNIPER_OAK])]
    assert find(REVOKED_SENSOR) == [(True, True, COPPER_FINCH, OTHER_COPPER_FINCH_FRIDGE)]
    assert find(MOVED_SENSOR) == [(False, True, None, None)]
    assert find(UUID(int=0)) == []


@pytest.mark.parametrize(
    "command",
    [
        "ALTER TABLE chilltrace.readings DISABLE ROW LEVEL SECURITY",
        "DROP POLICY own_chain ON chilltrace.readings",
        "CREATE POLICY open ON chilltrace.readings USING (true)",
        "SET ROLE chilltrace_tables",
        "SET ROLE chilltrace_lookup",
        "CREATE TABLE chilltrace.copy (id int)",
        "SELECT * FROM chilltrace_admin.migrations",
        "INSERT INTO chilltrace.sensor_assignments (sensor_id, chain_id, fridge_id)"
        " SELECT sensor_id, chain_id, fridge_id FROM chilltrace.sensor_assignments",
    ],
)
def test_the_back_end_cannot_switch_separation_off(conn, command):
    with pytest.raises(psycopg.errors.InsufficientPrivilege):
        conn.execute(command)


def test_the_back_end_cannot_ask_to_ignore_the_rules(conn, both_have_readings):
    conn.execute("SET row_security = off")
    with pytest.raises(psycopg.errors.InsufficientPrivilege):
        conn.execute("SELECT * FROM chilltrace.readings")


@pytest.mark.parametrize(
    ("minutes", "temperature", "flags"),
    [
        (0, 4, (False, False, False)),
        (-1, 4, (False, False, False)),
        (-3, 4, (True, False, False)),  # delayed
        (3, 4, (False, True, False)),  # clock fault
        (0, 200, (False, False, True)),  # implausible
        (0, 60, (False, False, False)),
        (0, "-40.01", (False, False, True)),
    ],
)
def test_the_database_flags_bad_readings_itself(conn, minutes, temperature, flags):
    with db.for_chain(conn, COPPER_FINCH):
        counter = add_reading(
            conn, COPPER_FINCH, taken_at=datetime.now(UTC) + timedelta(minutes=minutes), temperature_c=temperature
        )
        query = "SELECT delayed, clock_fault, implausible FROM chilltrace.readings WHERE counter = %s"
        assert conn.execute(query, (counter,)).fetchone() == flags
