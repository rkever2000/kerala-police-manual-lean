# Kerala Police Manual — Lean 4 Audit Seed

[![CI](https://github.com/rkever2000/kerala-police-manual-lean/actions/workflows/ci.yml/badge.svg)](https://github.com/rkever2000/kerala-police-manual-lean/actions/workflows/ci.yml)

> **Seed prototype — looking for Kerala-based legal reviewers, Malayalam contributors, and co-maintainers.**
> This repository was started remotely as an open, minimal seed project to invite collaboration. It is **not** a finished legal guide or authoritative database.

## Important Legal & Privacy Disclaimer

- **Not legal advice:** This project is an informational, educational, open-source prototype — **NOT legal advice**. Consistent with the *Advocates Act, 1961*, it does not provide automated legal advice or draft complaints.
- **Synthetic starter data:** All sample orders in `KeralaPoliceManual.lean` and `data/schema_example.json` are **synthetic placeholders**, not verbatim 1969 Kerala Police Manual text. Real statutes and Manual orders are never invented or copied from private publishers.
- **Legal status distinction:** Under the Kerala High Court ruling *Prasath C v. State of Kerala* (June 19, 2025), the **Kerala Police Manual** is internal administrative guidelines, **not a statute** — binding statutes (BNS 2023, BNSS 2023, Kerala Police Act 2011) and court rulings prevail.
- **English & Malayalam side-by-side rule:** Under the *Kerala Official Languages Act, 1969* and **Article 348(3)** (*Dr. Vinodkumar Jacob v. Vice Chancellor*, Kerala HC, Aug 25, 2025, `2025:KER:64455`), any future plain-Malayalam explanation sits alongside authoritative English / Gazette text. Machine-drafted Malayalam is clearly labeled `draft_machine_unreviewed`.
- **Copyright hygiene:** This repository relies strictly on public government texts / raw court orders plus original plain-language commentary (`Copyright Act, 1957` s. 52(1)(q)–(r) awareness). Never commit private headnotes or commercial Malayalam bare acts.
- **Privacy:** Zero accounts, zero PII. Do **not** submit personal FIRs, names of parties, or private case records in Issues or Pull Requests (`DPDP Act, 2023` & `DPDP Rules, 2025` awareness).

## What Lean 4 Checks (and What It Doesn't)

**Checked formally by Lean 4's kernel (`decide` / `omega`, no `sorry` or `native_decide`):**
- Unique order IDs across the sample corpus.
- Superseded statutory citations (Kerala Police Act 1960, IPC 1860, CrPC 1973) and whether each has a mapped replacement in `repealMap`.
- Broken internal cross-references between orders.
- Undefined glossary terms.
- Tagging of open-textured orders that require human legal judgment.
- A sample universal procedural theorem (`over_24h_requires_magistrate` — 24-hour custody gate modeled on BNSS s. 58 & s. 187).
- Gate 1 starter models (all tagged `pending_human_review` — see [Issue #2](https://github.com/rkever2000/kerala-police-manual-lean/issues/2)):
  - **BNSS s. 173(1)** — Zero FIR (area independence) & e-FIR 3-day signing gate.
  - **BNSS s. 35(3)/(5)** — notice of appearance & protection upon compliance.
  - **BNSS s. 173(3)** — preliminary inquiry (3 to <7 years, prior DySP-or-above approval, 14-day limit).

**Requires human legal review:**
- Interpreting open-textured standards (proportionality, public order, "reasonable").
- Verifying statutory nuances, amendments, Government Orders, PHQ circulars, and court rulings.
- Reviewing Malayalam translations alongside authoritative English text.

## Running Locally

Install [`elan`](https://github.com/leanprover/elan) (the Lean toolchain manager), then run:

```bash
lake build
lake exe kpm-audit
python3 scripts/check_axioms.py
```

## Roadmap

- **Gate 1 — Real high-impact procedural rules:** BNSS s. 35(3) physical notice, s. 58 24-hour custody limit, s. 173 Zero FIR / e-FIR 3-day signing, DySP preliminary inquiry permission, and acquitted-record removal.
- **Gate 2 — Volume I parsing & bilingual reference site:** Volume I PDF parsing into structured JSON plus an optional static Cloudflare Pages + Pagefind + Noto Sans Malayalam bilingual site.

## License

- Code is licensed under the **MIT License** (see [`LICENSE`](LICENSE)).
- Future original plain-language documentation and curated metadata may be tagged **CC-BY-4.0**.

## Related Open Projects & Credits

- [`OdeenChang/ca-law-lean`](https://github.com/OdeenChang/ca-law-lean)
- [`saientropy/lean-indian-law`](https://github.com/saientropy/lean-indian-law)
- [`pragyaangaur/BNS-Lean-Check`](https://github.com/pragyaangaur/BNS-Lean-Check)

See [`SOURCES.md`](SOURCES.md) for public reference links and [`CONTRIBUTING.md`](CONTRIBUTING.md) to get involved.
