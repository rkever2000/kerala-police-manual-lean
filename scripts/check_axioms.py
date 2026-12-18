#!/usr/bin/env python3
"""Verify Lean 4 theorems use only standard kernel axioms and no forbidden tokens."""

from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent

THEOREMS = [
    "KeralaPoliceManual.unique_order_ids",
    "KeralaPoliceManual.total_sample_orders",
    "KeralaPoliceManual.total_stale_count",
    "KeralaPoliceManual.stale_kpa1960_count",
    "KeralaPoliceManual.stale_ipc_count",
    "KeralaPoliceManual.stale_crpc_count",
    "KeralaPoliceManual.all_stale_have_mapping",
    "KeralaPoliceManual.exact_broken_internal_refs",
    "KeralaPoliceManual.exact_undefined_terms",
    "KeralaPoliceManual.exact_discretion_orders",
    "KeralaPoliceManual.exact_clean_procedural_orders",
    "KeralaPoliceManual.over_24h_requires_magistrate",
    "KeralaPoliceManual.zero_fir_ignores_station_area",
    "KeralaPoliceManual.efir_requires_signature_within_three_days",
    "KeralaPoliceManual.late_efir_not_taken_on_record",
    "KeralaPoliceManual.compliant_person_protected_without_reasons",
    "KeralaPoliceManual.prelim_inquiry_requires_dysp_and_14d",
    "KeralaPoliceManual.prelim_inquiry_punishment_bounds",
]

FORBIDDEN_AXIOMS = {"sorryAx", "Lean.ofReduceBool", "Lean.trustCompiler"}
FORBIDDEN_KEYWORDS = ("sorry", "admit", "native_decide")


def strip_lean_comments(source: str) -> str:
    """Remove Lean line comments (--) and nested block comments (/- ... -/)."""
    out: list[str] = []
    i = 0
    n = len(source)
    block_depth = 0
    in_string = False

    while i < n:
        ch = source[i]
        nxt = source[i + 1] if i + 1 < n else ""

        if block_depth > 0:
            if ch == "/" and nxt == "-":
                block_depth += 1
                i += 2
            elif ch == "-" and nxt == "/":
                block_depth -= 1
                i += 2
            else:
                if ch == "\n":
                    out.append("\n")
                i += 1
            continue

        if in_string:
            if ch == "\\" and i + 1 < n:
                out.append("  ")
                i += 2
            elif ch == '"':
                in_string = False
                out.append(" ")
                i += 1
            else:
                out.append("\n" if ch == "\n" else " ")
                i += 1
            continue

        if ch == "-" and nxt == "-":
            while i < n and source[i] != "\n":
                i += 1
            continue

        if ch == "/" and nxt == "-":
            block_depth = 1
            i += 2
            continue

        if ch == '"':
            in_string = True
            out.append(" ")
            i += 1
            continue

        out.append(ch)
        i += 1

    return "".join(out)


def check_source_keywords() -> list[str]:
    errors: list[str] = []
    lean_files = sorted(
        p for p in ROOT.rglob("*.lean") if ".lake" not in p.parts and "build" not in p.parts
    )
    if not lean_files:
        errors.append("No .lean files found.")
        return errors

    pattern = re.compile(r"\b(" + "|".join(FORBIDDEN_KEYWORDS) + r")\b")
    for path in lean_files:
        cleaned = strip_lean_comments(path.read_text(encoding="utf-8"))
        for match in pattern.finditer(cleaned):
            line_no = cleaned.count("\n", 0, match.start()) + 1
            errors.append(
                f"{path.relative_to(ROOT)}:{line_no}: forbidden token '{match.group(1)}'"
            )
    return errors


def check_theorem_axioms() -> list[str]:
    snippet_lines = ["import KeralaPoliceManual"]
    for thm in THEOREMS:
        snippet_lines.append(f"#print axioms {thm}")
    snippet = "\n".join(snippet_lines) + "\n"

    result = subprocess.run(
        ["lake", "env", "lean", "--stdin"],
        cwd=ROOT,
        input=snippet,
        text=True,
        capture_output=True,
    )
    if result.returncode != 0:
        return [
            "lake env lean --stdin failed:",
            result.stdout.strip(),
            result.stderr.strip(),
        ]

    output = result.stdout + "\n" + result.stderr
    print(output.strip())

    errors: list[str] = []
    for bad in sorted(FORBIDDEN_AXIOMS):
        if re.search(r"\b" + re.escape(bad) + r"\b", output):
            errors.append(f"Forbidden axiom detected: {bad}")

    for thm in THEOREMS:
        if thm not in output:
            errors.append(f"Missing axiom report for theorem: {thm}")

    return errors


def main() -> int:
    errors = check_source_keywords()
    errors.extend(check_theorem_axioms())

    if errors:
        print("\nAXIOM CHECK FAILED:", file=sys.stderr)
        for err in errors:
            if err:
                print(f"  - {err}", file=sys.stderr)
        return 1

    print("\nOK: All theorems verified with standard kernel axioms only; no forbidden tokens.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
