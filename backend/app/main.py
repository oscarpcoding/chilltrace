"""The ChillTrace back-end. One route so far: the health check."""

import logging
import uuid

from fastapi import FastAPI
from fastapi.responses import JSONResponse
from starlette.datastructures import MutableHeaders

from app import db
from app.config import Settings, load_settings

log = logging.getLogger("chilltrace")

SECURITY_HEADERS = {
    "Cache-Control": "no-store",
    "Content-Security-Policy": "default-src 'none'; frame-ancestors 'none'",
    "Referrer-Policy": "no-referrer",
    "X-Content-Type-Options": "nosniff",
    "X-Frame-Options": "DENY",
}


class SafeResponses:
    """Adds security headers to every reply and turns any crash into a generic one.

    FastAPI's own handler for unexpected errors passes the error on afterwards, and the
    server then logs its full text. Catching it here keeps that text out of the log.
    """

    def __init__(self, app):
        self.app = app

    async def __call__(self, scope, receive, send):
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        started = False

        async def send_with_headers(message):
            nonlocal started
            if message["type"] == "http.response.start":
                started = True
                headers = MutableHeaders(scope=message)
                for name, value in SECURITY_HEADERS.items():
                    headers[name] = value
            await send(message)

        try:
            await self.app(scope, receive, send_with_headers)
        except Exception as error:
            reference = uuid.uuid4().hex
            log.error("unexpected error reference=%s type=%s", reference, type(error).__name__)
            if not started:
                reply = JSONResponse({"error": "Something went wrong", "reference": reference}, status_code=500)
                await reply(scope, receive, send_with_headers)


def create_app(settings: Settings | None = None) -> FastAPI:
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s %(message)s")
    settings = settings or load_settings()

    # The automatic API pages are off, so they can't list our routes to a stranger (SR-35).
    app = FastAPI(title="ChillTrace", docs_url=None, redoc_url=None, openapi_url=None)
    app.add_middleware(SafeResponses)

    @app.get("/health")
    def health() -> JSONResponse:
        if db.is_ready(settings):
            return JSONResponse({"status": "ok"})
        return JSONResponse({"status": "unavailable"}, status_code=503)

    return app
