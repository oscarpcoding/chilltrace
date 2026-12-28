"""SR-19: an error never shows its inner workings, in the reply or in the log."""

MARKER = "fake-private-detail"


def test_a_crash_gives_a_generic_reply(app, client, caplog):
    @app.get("/crash")
    def crash():
        raise RuntimeError(MARKER)

    reply = client.get("/crash")

    assert reply.status_code == 500
    assert set(reply.json()) == {"error", "reference"}
    assert reply.json()["error"] == "Something went wrong"
    assert reply.headers["X-Content-Type-Options"] == "nosniff"
    for text in (reply.text, caplog.text):
        assert MARKER not in text
        assert "Traceback" not in text
    # The reference lets us match a user's report to the log line.
    assert reply.json()["reference"] in caplog.text


def test_settings_never_print_the_password(settings):
    # "is False" so that a failure doesn't print the password either.
    assert (settings.db_password in repr(settings)) is False
