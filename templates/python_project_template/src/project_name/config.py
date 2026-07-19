"""Safe configuration loading based on the Python standard library."""

import os
import tomllib
from dataclasses import dataclass
from pathlib import Path
from typing import Any

PROJECT_ROOT = Path(__file__).resolve().parents[2]


class ConfigurationError(RuntimeError):
    """Raised when required application configuration is missing or invalid."""


@dataclass(frozen=True)
class Settings:
    """Validated application settings."""

    name: str
    environment: str
    log_level: str
    data_directory: Path


def _required_text(mapping: dict[str, Any], key: str) -> str:
    value = mapping.get(key)
    if not isinstance(value, str) or not value.strip():
        raise ConfigurationError(f"Required setting app.{key} is missing or empty")
    return value.strip()


def load_config(path: Path | None = None) -> Settings:
    """Load TOML configuration and resolve relative paths from the project root."""
    config_path = path or PROJECT_ROOT / "config" / "default.toml"
    try:
        with config_path.open("rb") as stream:
            document = tomllib.load(stream)
    except (OSError, tomllib.TOMLDecodeError) as exc:
        raise ConfigurationError(f"Unable to load configuration: {config_path}") from exc

    app = document.get("app")
    if not isinstance(app, dict):
        raise ConfigurationError("Required [app] configuration table is missing")

    data_value = _required_text(app, "data_directory")
    data_path = Path(data_value)
    if not data_path.is_absolute():
        data_path = (PROJECT_ROOT / data_path).resolve()

    return Settings(
        name=_required_text(app, "name"),
        environment=os.environ.get("APP_ENV", _required_text(app, "environment")),
        log_level=_required_text(app, "log_level").upper(),
        data_directory=data_path,
    )
