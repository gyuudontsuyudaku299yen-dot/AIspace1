"""Command-line entry point."""

from .config import load_config
from .logging_config import configure_logging


def main() -> int:
    """Load configuration, initialize logging, and report readiness."""
    settings = load_config()
    logger = configure_logging(settings.log_level)
    logger.info("Application started in %s mode", settings.environment)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
