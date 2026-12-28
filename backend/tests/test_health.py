from dataclasses import replace

import pytest
from fastapi.testclient import TestClient

from app.config import ConfigError, load_settings
from app.main import create_app


def test_health_passes_with_the_real_database(client):
    reply = client.get("/health")
    assert (reply.status_code, reply.json()) == (200, {"status": "ok"})


def test_health_fails_safely_when_the_database_is_down(settings, caplog):
    down = replace(settings, db_host="127.0.0.1")  # nothing listens here
    reply = TestClient(create_app(down)).get("/health")
    assert (reply.status_code, reply.json()) == (503, {"status": "unavailable"})
    assert "database check failed" in caplog.text
    for detail in ("127.0.0.1", settings.db_user, settings.db_password):
        assert (detail in caplog.text) is False


@pytest.mark.parametrize("name", ["DB_HOST", "DB_NAME", "DB_USER", "DB_PASSWORD_FILE", "DB_CA_FILE"])
def test_the_app_refuses_to_start_without_a_setting(monkeypatch, name):
    monkeypatch.delenv(name)
    with pytest.raises(ConfigError, match=name):
        load_settings()


def test_the_app_refuses_to_start_with_an_empty_password(monkeypatch, tmp_path):
    empty = tmp_path / "password"
    empty.write_text("\n")
    monkeypatch.setenv("DB_PASSWORD_FILE", str(empty))
    with pytest.raises(ConfigError, match="empty"):
        load_settings()
