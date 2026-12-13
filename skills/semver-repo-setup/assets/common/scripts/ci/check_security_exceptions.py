"""Validate the security exceptions registry (.github/security-exceptions.yml).

Each exception must be justified (`reason`), signed (`author`), tied to an
identifier (`cve`) and dated (`expires`, YYYY-MM-DD format). An expired
exception fails this script (and so the CI): renew it or remove it.

Usage: ``uv run python scripts/ci/check_security_exceptions.py`` (PyYAML required).
"""

from __future__ import annotations

import datetime as dt
import sys
from pathlib import Path

import yaml

REGISTRY = Path(__file__).resolve().parents[2] / ".github" / "security-exceptions.yml"
REQUIRED_FIELDS = ("cve", "reason", "author", "expires")


def check_registry(path: Path, today: dt.date) -> list[str]:
    errors: list[str] = []
    data = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
    exceptions = data.get("exceptions") or []
    if not isinstance(exceptions, list):
        return [f"{path}: the \"exceptions\" key must be a list."]

    for index, exception in enumerate(exceptions, start=1):
        if not isinstance(exception, dict):
            errors.append(f"Exception #{index}: must be a YAML mapping.")
            continue
        missing = [field for field in REQUIRED_FIELDS if not exception.get(field)]
        if missing:
            errors.append(
                f"Exception #{index} ({exception.get('cve', '?')}): "
                f"missing required fields: {', '.join(missing)}."
            )
            continue
        try:
            expires = dt.date.fromisoformat(str(exception["expires"]))
        except ValueError:
            errors.append(
                f"Exception #{index} ({exception['cve']}): invalid \"expires\" "
                f"date ({exception['expires']!r}), expected YYYY-MM-DD."
            )
            continue
        if expires < today:
            errors.append(
                f"Exception #{index} ({exception['cve']}): expired since "
                f"{expires.isoformat()} — renew or remove the entry."
            )
    return errors


def main() -> int:
    if not REGISTRY.is_file():
        print(f"❌ Registry not found: {REGISTRY}")
        return 1
    errors = check_registry(REGISTRY, dt.datetime.now(dt.UTC).date())
    if errors:
        print("❌ Invalid security exceptions registry:")
        for error in errors:
            print(f"   - {error}")
        return 1
    print("✅ Valid security exceptions registry (no expired exception).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
