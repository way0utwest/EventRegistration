"""Flyway custom SQLFluff rules that flag T-SQL too new for SQL Server 2019."""
from sqlfluff.core.plugin import hookimpl


@hookimpl
def get_rules():
    # Import here, not at module level, so SQLFluff loads the plugin cleanly.
    from .ss22.rules import RULES as RULES_2022
    from .ss25.rules import RULES as RULES_2025

    return RULES_2022 + RULES_2025


@hookimpl
def load_default_config():
    return {}


@hookimpl
def get_configs_info():
    return {}
