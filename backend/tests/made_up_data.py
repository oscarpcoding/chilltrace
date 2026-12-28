"""The made-up chains, fridges and sensors in db/seed-test.sql."""

import itertools
import time
from datetime import UTC, datetime
from uuid import UUID

COPPER_FINCH = UUID("c0000000-0000-4000-8000-000000000001")
JUNIPER_OAK = UUID("c0000000-0000-4000-8000-000000000002")
FRIDGE = {
    COPPER_FINCH: UUID("f0000000-0000-4000-8000-000000000001"),
    JUNIPER_OAK: UUID("f0000000-0000-4000-8000-000000000002"),
}
OTHER_COPPER_FINCH_FRIDGE = UUID("f0000000-0000-4000-8000-000000000003")
SENSOR = {
    COPPER_FINCH: UUID("50000000-0000-4000-8000-000000000001"),
    JUNIPER_OAK: UUID("50000000-0000-4000-8000-000000000002"),
}
MOVED_SENSOR = UUID("50000000-0000-4000-8000-000000000003")
REVOKED_SENSOR = UUID("50000000-0000-4000-8000-000000000004")
CUT_OFF_PARTNERS_SENSOR = UUID("50000000-0000-4000-8000-000000000005")

counters = itertools.count(time.time_ns())


def add_reading(conn, chain, **changes):
    row = {
        "chain_id": chain,
        "fridge_id": FRIDGE[chain],
        "sensor_id": SENSOR[chain],
        "counter": next(counters),
        "taken_at": datetime.now(UTC),
        "temperature_c": 4,
        "signed_message": b"test",
        "signature": b"test",
    } | changes
    conn.execute(
        "INSERT INTO chilltrace.readings (chain_id, fridge_id, sensor_id, counter, taken_at, temperature_c,"
        " signed_message, signature) VALUES (%(chain_id)s, %(fridge_id)s, %(sensor_id)s, %(counter)s,"
        " %(taken_at)s, %(temperature_c)s, %(signed_message)s, %(signature)s)",
        row,
    )
    return row["counter"]
