"""Settings, read once at start-up. The app refuses to start if one is missing."""

import os
from dataclasses import dataclass, field
from pathlib import Path


class ConfigError(RuntimeError):
    """Names the setting that is wrong, never its value."""


@dataclass(frozen=True)
class Settings:
    db_host: str
    db_name: str
    db_user: str
    db_password: str = field(repr=False)  # keeps it out of logs if this is ever printed
    db_ca_file: str  # the authority that must have issued the database's certificate


def _required(name: str) -> str:
    value = os.environ.get(name, "").strip()
    if not value:
        raise ConfigError(f"{name} is not set")
    return value


def load_settings() -> Settings:
    try:
        password = Path(_required("DB_PASSWORD_FILE")).read_text(encoding="utf-8").strip()
    except OSError:
        raise ConfigError("DB_PASSWORD_FILE can't be read") from None
    if not password:
        raise ConfigError("DB_PASSWORD_FILE is empty")
    return Settings(
        db_host=_required("DB_HOST"),
        db_name=_required("DB_NAME"),
        db_user=_required("DB_USER"),
        db_password=password,
        db_ca_file=_required("DB_CA_FILE"),
    )
