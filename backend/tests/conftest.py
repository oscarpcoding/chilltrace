import pytest
from fastapi.testclient import TestClient

from app import db
from app.config import load_settings
from app.main import create_app


@pytest.fixture
def settings():
    return load_settings()


@pytest.fixture
def conn(settings):
    with db.connect(settings) as connection:
        yield connection


@pytest.fixture
def app(settings):
    return create_app(settings)


@pytest.fixture
def client(app):
    return TestClient(app)
