# Contributing

Thank you for helping build an open, accurate, verifiable reference seed for the Kerala Police Manual! You do **not** need to know Lean 4 to contribute.

## Ground Rules

- **No legal advice:** Keep all text informational and educational.
- **No copyrighted publisher text:** Share only public government/court links and original plain-language summaries.
- **No PII or private records:** Never post personal FIRs, names of accused/victims/witnesses, phone numbers, or case files.
- **Lean kernel integrity:** Pull requests touching `.lean` files must pass `lake build`, `lake exe kpm-audit`, and `python3 scripts/check_axioms.py` with **no** `sorry`, `admit`, `axiom`, or `native_decide`.

## Four Ways to Contribute

### 1. Legal Reviewers (no Lean needed)
Kerala advocates, retired police officers, and law clinics can use the **Legal or Malayalam wording review** issue template to check:
- Whether citations match current law (KPA 2011, BNS 2023, BNSS 2023) and court rulings.
- Distinctions between binding statutes and administrative guidelines.
- Mandatory ("shall") vs. discretionary ("may") phrasing.

### 2. Malayalam & Plain-Language Reviewers (no Lean needed)
Help maintain a consistent English–Malayalam legal glossary so every plain-Malayalam summary sits accurately alongside authoritative English / Gazette text. Flag any item marked `draft_machine_unreviewed`.

### 3. Source & RTI Collectors (no Lean needed)
Indian citizens (including NRIs) can use **RTI Act s. 4(1)(b)(v)** via the [Kerala RTI Online Portal](https://rtiportal.kerala.gov.in) to locate missing Volumes II–IV, Standing Order amendments, and PHQ circulars. Submit **links and metadata** via the **Missing circular, Standing Order, or legal update** issue template — never copyrighted publisher books or personal records.

### 4. Lean 4 / Python / Web Developers
- Add or refine formal models and kernel-checked theorems (`decide` / `omega`).
- Improve CI checks (`scripts/check_axioms.py`, `.github/workflows/ci.yml`).
- Help plan Gate 2: structured PDF-to-JSON parsing and an optional bilingual static site (Cloudflare Pages + Pagefind + Noto Sans Malayalam).
