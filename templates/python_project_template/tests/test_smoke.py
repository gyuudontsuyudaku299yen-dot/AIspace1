from pathlib import Path

from {{PACKAGE_NAME}}.__main__ import main
from {{PACKAGE_NAME}}.config import load_config
from {{PACKAGE_NAME}}.logging_config import configure_logging


def test_default_config_loads() -> None:
    settings = load_config()
    assert settings.name == "{{PROJECT_NAME}}"
    assert settings.data_directory.is_absolute()


def test_logging_writes_utf8_file(tmp_path: Path) -> None:
    logger = configure_logging(log_dir=tmp_path)
    logger.info("smoke message")
    for handler in logger.handlers:
        handler.flush()
    assert "smoke message" in (tmp_path / "application.log").read_text(encoding="utf-8")


def test_main_returns_success() -> None:
    assert main() == 0
