"""FastAPI application."""

from fastapi import FastAPI

from __PACKAGE__ import __version__

app = FastAPI(title="__TITLE__", version=__version__, description="__DESCRIPTION__")


@app.get("/health", tags=["ops"])
def health() -> dict[str, str]:
    """Liveness probe: status and deployed version."""
    return {"status": "ok", "version": __version__}
