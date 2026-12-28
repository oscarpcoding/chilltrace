"""Tests for the front door. scripts/check-setup.sh runs them inside the shipped image."""

import asyncio
import time
import unittest
from unittest.mock import patch

import forward

DOOR = ("127.0.0.1", 8000)


async def echo(reader, writer):
    """A stand-in back-end that sends back whatever it gets."""
    while data := await reader.read(100):
        writer.write(data)
    writer.close()


class FrontDoor(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.backend = await asyncio.start_server(echo, "127.0.0.1", 9000)
        self.address = patch.object(forward, "BACKEND", ("127.0.0.1", 9000))
        self.address.start()
        self.door = asyncio.create_task(forward.main())
        await asyncio.sleep(0.2)

    async def asyncTearDown(self):
        self.door.cancel()
        self.backend.close()
        self.address.stop()

    async def test_passes_data_both_ways(self):
        reader, writer = await asyncio.open_connection(*DOOR)
        writer.write(b"hello")
        self.assertEqual(await asyncio.wait_for(reader.read(100), 2), b"hello")
        writer.close()

    async def test_drops_silent_connections_and_lets_others_in(self):
        silent = [await asyncio.open_connection(*DOOR) for _ in range(forward.MAX_CONNECTIONS)]
        await asyncio.sleep(0.2)
        # Full, so the next one is turned away.
        reader, _ = await asyncio.open_connection(*DOOR)
        self.assertEqual(await asyncio.wait_for(reader.read(1), 2), b"")
        for reader, _ in silent:
            self.assertEqual(await asyncio.wait_for(reader.read(1), 12), b"")
        await self.test_passes_data_both_ways()

    async def test_closes_a_connection_that_drips_data(self):
        with patch.object(forward, "TOTAL_SECONDS", 1, create=True):
            reader, writer = await asyncio.open_connection(*DOOR)
            start = time.monotonic()
            while time.monotonic() - start < 4:
                try:
                    writer.write(b".")
                    if await asyncio.wait_for(reader.read(1), 1) == b"":
                        break
                except OSError:
                    break
                await asyncio.sleep(0.1)
            self.assertLess(time.monotonic() - start, 3, "still open after its total time was up")

    def test_total_time_is_a_minute_at_most(self):
        self.assertLessEqual(getattr(forward, "TOTAL_SECONDS", float("inf")), 60)


if __name__ == "__main__":
    unittest.main()
