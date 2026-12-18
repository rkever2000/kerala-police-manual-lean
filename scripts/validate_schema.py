#!/usr/bin/env python3
"""Validate bilingual rule JSON files in data/ with zero external dependencies."""

from pathlib import Path
import importlib.util
import json
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data"


def load_checked_theorems() -> set[str]:
    """Load the verified THEOREMS list from scripts/check_axioms.py."""
    path = ROOT / "scripts" / "check_axioms.py"
    spec = importlib.util.spec_from_file_location("check_axioms", path)
    if spec is None or spec.loader is None:
        return set()
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return set(getattr(mod, "THEOREMS", []))


CHECKED_THEOREMS = load_checked_theorems()

REQUIRED_KEYS = {
    "id",
    "title",
    "authority_type",
    "verification_status",
    "last_verified_date",
    "disclaimer",
    "source_citations",
    "translations",
}

VALID_AUTHORITY_TYPES = {
    "binding_statute",
    "administrative_guideline",
    "court_ruling",
}

VALID_VERIFICATION_STATUSES = {
    "lean_checked",
    "legacy_superseded",
    "pending_human_review",
}

DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")


def validate_file(path: Path) -> list[str]:
    errors: list[str] = []
    rel = path.relative_to(ROOT)

    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        return [f"{rel}: invalid JSON ({exc})"]

    if not isinstance(data, dict):
        return [f"{rel}: top-level value must be a JSON object"]

    missing = sorted(REQUIRED_KEYS - data.keys())
    if missing:
        errors.append(f"{rel}: missing required keys: {', '.join(missing)}")

    auth = data.get("authority_type")
    if auth not in VALID_AUTHORITY_TYPES:
        errors.append(
            f"{rel}: invalid authority_type '{auth}' "
            f"(expected one of {sorted(VALID_AUTHORITY_TYPES)})"
        )

    vstatus = data.get("verification_status")
    if vstatus not in VALID_VERIFICATION_STATUSES:
        errors.append(
            f"{rel}: invalid verification_status '{vstatus}' "
            f"(expected one of {sorted(VALID_VERIFICATION_STATUSES)})"
        )

    date_val = data.get("last_verified_date")
    if not isinstance(date_val, str) or not DATE_RE.match(date_val):
        errors.append(f"{rel}: last_verified_date must match YYYY-MM-DD (got '{date_val}')")

    disclaimer = data.get("disclaimer")
    if not isinstance(disclaimer, str) or not disclaimer.strip():
        errors.append(f"{rel}: disclaimer must be a non-empty string")

    citations = data.get("source_citations")
    if not isinstance(citations, list) or not citations:
        errors.append(f"{rel}: source_citations must be a non-empty list")
    else:
        for idx, c in enumerate(citations):
            if not isinstance(c, dict):
                errors.append(f"{rel}: source_citations[{idx}] must be an object")
                continue
            for key in ("statute", "section", "authority_type"):
                if not isinstance(c.get(key), str) or not c[key].strip():
                    errors.append(f"{rel}: source_citations[{idx}].{key} must be non-empty")
            if c.get("authority_type") not in VALID_AUTHORITY_TYPES:
                errors.append(
                    f"{rel}: source_citations[{idx}].authority_type "
                    f"'{c.get('authority_type')}' is invalid"
                )

    translations = data.get("translations")
    if not isinstance(translations, dict):
        errors.append(f"{rel}: translations must be an object containing 'en' and 'ml'")
    else:
        for lang in ("en", "ml"):
            entry = translations.get(lang)
            if not isinstance(entry, dict):
                errors.append(f"{rel}: translations.{lang} must be an object")
                continue
            for key in ("status", "summary"):
                if not isinstance(entry.get(key), str) or not entry[key].strip():
                    errors.append(f"{rel}: translations.{lang}.{key} must be non-empty")

    if "lean_theorems" in data:
        theorems = data["lean_theorems"]
        if not isinstance(theorems, list) or not theorems:
            errors.append(f"{rel}: lean_theorems must be a non-empty list when present")
        else:
            for thm in theorems:
                if not isinstance(thm, str) or thm not in CHECKED_THEOREMS:
                    errors.append(
                        f"{rel}: lean_theorems entry '{thm}' is not registered in "
                        "scripts/check_axioms.py"
                    )

    return errors


def main() -> int:
    if not DATA_DIR.is_dir():
        print("No data/ directory found.", file=sys.stderr)
        return 1

    json_files = sorted(DATA_DIR.glob("*.json"))
    if not json_files:
        print("No JSON files found in data/.", file=sys.stderr)
        return 1

    all_errors: list[str] = []
    for path in json_files:
        all_errors.extend(validate_file(path))

    if all_errors:
        print("SCHEMA VALIDATION FAILED:", file=sys.stderr)
        for err in all_errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"OK: Validated {len(json_files)} JSON rule file(s) in data/.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
