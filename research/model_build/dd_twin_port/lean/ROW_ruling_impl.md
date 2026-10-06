<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 4 — IMPLEMENTING THE RULINGS LEFT WITH THE PRINCIPAL (no battery, no model change)
Tag: (none — no battery; the ledger edit is a LICENCE RESTATEMENT, not a model change)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/aux/equivalence_ledger.txt, research/model_build/dd_twin_port/lean/ROW_ruling_impl.md
Snapshot: research/model_build/dd_twin_port/lean/snap_ruling_impl/

## Object — three items were left with the principal; the principal says implement
1. **R14(iii)** — refused provisionally at §1.-343 and filed ⇒ CONFIRM **REFUSED**, now RULED.
2. **R18(a)** — refused provisionally, and §1.-344 then MEASURED the admission rationale (`eps_ustar`
   min 0.7043, `eps_pop_bar` min 0.7908 at the certificate's own quarter, every state — **14–16× the
   5 % wall**, 0 of 2 eligible) ⇒ CONFIRM **REFUSED**; **R18 CLOSES**.
3. **R18(b)'s owed edit** — §1.-343 ruled the `SIGN NOT LICENSED` note FALSE but left it OWED ⇒ **DO
   IT**, under the authority `check_ledger_freshness.py:30` names: *"the ledger is RULED — only the
   principal withdraws or restates a licence"*.
⚠ **What the note is:** a trailing two-word verdict on the WHOLE `UP-financial` row (`:64`, four legs,
not two). Its SHORT-NAMED-TERMS body is sound and **is not touched**; only the inference from that
body to a sign exemption is corrected. ⚠ The R18 MECHANISM question is **not** decided — no
measurement I have decides it — and is filed as row **`M10`**.

## Edits
1. `dd_twin/aux/equivalence_ledger.txt:64` — a dated `[CORRECTED 2026-09-07, §1.-346]` clause in the
   row's own idiom (it already carries `[RESTATED 2026-08-25]` and `[CORRECTED 2026-09-01, D2]`),
   **QUOTING the superseded words rather than deleting them**. 2. R14/R18 notes; row `M10`; §1.-346.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1+P2 | the row keeps **exactly 8** pipe-delimited fields (`check_equivalence.py:45`'s assert) and **Check Z stays at 41** | a stray pipe silently reshapes the row so Check Z reads the wrong column; a moved count means the note WAS load-bearing and the edit changed scoring |
| P3 | **Check L PASSES** and my text creates no false `A vs B` numeric pair (`NUMPAIR` = `(name)? num vs num`, `check_ledger_freshness.py:58`) | writing "0.7043 vs 0.05" would mint a fake grounds-pair and make the row look STALE |
| P4 | no behaviour changes anywhere: **0 code files** branch on `SIGN NOT LICENSED` | a code hit means this is not a prose fix and needs a battery |
| P5+P6 | the superseded words are QUOTED, not deleted, and the SHORT-NAMED-TERMS body stays byte-identical; the rest of the sweep is unchanged (BR FAIL 1, W FAIL, Check O PASS, others PASS) | deleting history breaks the repo's `[superseded]` convention |
| P7 | ⚠ DISCLOSURE: `equivalence_legs.csv`/`equivalence_report.txt` keep the OLD note until the next battery regenerates them | the battery copies the note, this edit does not — saying so stops a reader reading the stale copies as a contradiction |
## VERDICT — 2026-09-07
| # | MET? | evidence |
|---|---|---|
| P1+P2 | **MET** | 7 pipes ⇒ **8 fields**, parsed without tripping the `len(p) == 8` assert; **Check Z FAIL(41)** identical at both ends — scoring did not move |
| P3 | **MET** | **Check L PASS**; `NUMPAIR.findall(correction)` = **`[]`** — no false `A vs B` grounds-pair minted |
| P4 | **MET** | 0 code files branch on `SIGN NOT LICENSED` (verified before the edit); no battery owed |
| P5+P6 | **MET** | superseded words quoted verbatim inside `[CORRECTED 2026-09-07, §1.-346]`, body byte-identical (only the trailing verdict replaced); sweep otherwise unchanged — BR FAIL(1), W FAIL, C/V/R/T/L/Q/MJ/MF/A PASS, Check O PASS |
| P7 | disclosure | `equivalence_legs.csv` / `equivalence_report.txt` still carry the OLD note until the next battery regenerates them — stated, not fixed |

**Clause line:** clauses 1–5 **NOT MEASURED** (no battery, `.mod`, pin row or MATLAB). ⚖ **LAND.**
Pins moved: none. Twin unchanged `737d70bf9331`.

**What it settles**
1. ⚖ **R14(iii) CONFIRMED REFUSED**, no longer filed — weakening a kill clause so a parked stage can
   pass is clause 4's forbidden move one level up. Reversal: a register entry re-opening (iii).
2. ⚖ **R18 CLOSES.** (a) refused on §1.-344's measurement; (b)'s owed correction is **DONE**.
3. ⭐ **A FALSE LICENCE HAD BEEN STANDING SINCE §1.-323.** `SIGN NOT LICENSED` claimed an exemption
   requiring R8-block membership, and the block has held **zero** members since §1.-323 emptied it.
   It outlived its basis by two weeks because nothing reads a ledger row's *note*: Check Z reads its
   *verdict*, Check L its *numbers*. ⚠ Check Q's class one level out — a row can be true, its numbers
   fresh, and its **conclusion** false.
4. ⚠ **THE MECHANISM QUESTION IS NOT DECIDED AND IS NOT DECIDABLE BY WHAT I HAVE.** Whether these
   legs go wrong from an upstream prices defect or from the FX port is untouched by this row and by
   §1.-345's ordering (which localises to row 3.3 — the rival hypothesis's *own* channel). Filed as
   measurement row **`M10`**, needing no ruling. Refusing to settle it here is the point.

**Next:** `4b-M1`, `3.8C`, `5.6`, `M10`; `5.5` blocked on 3.1, Phase 3 parked.
