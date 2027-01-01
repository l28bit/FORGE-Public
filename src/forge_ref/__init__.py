"""FORGE reference application used to qualify Linux packaging."""

from forge_ref.version import get_version

__all__ = ["get_version"]
__version__ = get_version()
