"""The front door: passes connections to the back-end, unchanged.

Local only. In production, AWS load balancers do this job.

Docker needs a network with a way out to publish a port. This container sits on that
network so the back-end doesn't have to. It holds no password and can't reach the database.
"""

import asyncio

BACKEND = ("backend", 8000)
MAX_CONNECTIONS = 100
IDLE_SECONDS = 10  # silent connections would otherwise use up every place
TOTAL_SECONDS = 60  # so sending a little at a time doesn't get round the idle limit


async def copy(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
    try:
        while data := await asyncio.wait_for(reader.read(65536), IDLE_SECONDS):
            writer.write(data)
            await writer.drain()
    except (OSError, TimeoutError):
        pass  # one side went away or fell silent: close both
    finally:
        writer.close()


async def main() -> None:
    open_now = 0

    async def handle(reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
        nonlocal open_now
        if open_now >= MAX_CONNECTIONS:
            writer.close()
            return
        open_now += 1
        try:
            to_reader, to_writer = await asyncio.wait_for(asyncio.open_connection(*BACKEND), 5)
        except (OSError, TimeoutError):
            print("back-end not reachable", flush=True)
        else:
            try:
                async with asyncio.timeout(TOTAL_SECONDS):
                    await asyncio.gather(copy(reader, to_writer), copy(to_reader, writer))
            except TimeoutError:
                pass  # time is up: both sides are closed
        finally:
            writer.close()
            open_now -= 1

    async with await asyncio.start_server(handle, "0.0.0.0", 8000) as server:
        await server.serve_forever()


if __name__ == "__main__":
    asyncio.run(main())
