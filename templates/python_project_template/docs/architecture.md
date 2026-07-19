# Architecture

The project uses a `src` layout. Configuration is loaded by `config.py`, logging is initialized by `logging_config.py`, and `__main__.py` is the executable entry point. Runtime dependencies must flow inward toward standard-library domain code.
