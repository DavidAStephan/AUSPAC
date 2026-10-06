<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW 7.1 — `class_bands.txt` v2: the SIGN column, the missing arms, and the regime fan (instrument-only)
Tag: L49I (INSTRUMENT-ONLY — no `.mod` change, no battery owed; the 5.2/L48P precedent)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5
Files: dd_twin/parity/class_bands.txt, dd_twin/aux/p_entries.py, dd_twin/aux/p_entries_report.txt, research/model_build/dd_twin_port/lean/ROW_7.1.md
Snapshot: research/model_build/dd_twin_port/lean/snap_7.1/

## Object
Driver `research/model_build/dd_twin_port/WORKFLOW_dd_twin_THREE_REGIME_PRODUCTION_2026-09-12.md` §4 Phase 7 row 7.1. v1 is
36 rows over 5 arms with no sign information and no regime dimension. D2/D3 of §1 need (a) bands on
every arm the class publishes anything for, (b) a **SIGN column** so clause 3′ can ask "does the
CLASS agree on a sign?" instead of "does production's certificate agree?", and (c) **regime-specific
rows** where the class publishes a fan, so D4 is scored against something rather than asserted.

**SOURCE DISCIPLINE.** Every added cell is transcribed from
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/D_cross_model_irf_comparison.md` §1 (the per-model tables,
each cell carrying its own `[vec]`/`[read]`/`[stated]` status and PDF page in D §0.1) and §2 (the
verdict tables). **Nothing is typed from memory and nothing is read off a PDF here** — D is the
transcription of record, it carries the page cites, and re-extracting a vector path would create a
second copy of a fact that can drift from the first (this repo's dominant failure mode).

## FORMAT CHANGE (v1 → v2), and why it is backward compatible
v1: `shock | leg | lo | hi | source`.  v2: `shock | leg | lo | hi | SIGN | source`.
Every existing MATLAB reader (`equivalence_battery.m:309-320`, `class_table_probe.m:393-398`,
`monetary_irf.m:722-731`) parses `pp{1..4}` under a `numel(pp) >= 5` guard and **reads no later
field**, so inserting a 5th column is a no-op for all three. The one reader that does take field 5
is `aux/p_entries.py:216` (`b[..] = (f[2], f[3], f[4])`, the *source* text) — changed to `f[-1]`,
which is the source in v1 and in v2 alike.
**Regime rows use the existing `@` tag convention** (`leg@R0` / `leg@HY` / `leg@MCE`), the same
device v1 already uses for `cpi_inflation_yy_pp@RBA` and `i10y_ann_pp@AU`. A tagged leg name does
not equal a plain one, so `class_table_probe`'s exact-match lookup ignores them and **no existing
verdict can move**; the 7.2 scoreboard reads them.
**SIGN values:** `AGREE+` / `AGREE-` (every source in the band agrees on that sign), `SPLIT` (the
sources disagree on sign — the band then spans zero), `NA` (one source only, or sign not
established). Computed from the band and D's own SPLIT annotations, never composed.
**BIPHASIC RULE (new, stated once):** where the class publishes two lobes (D §2.2's `eps_g`
consumption and business investment), the band is placed on the lobe with the **larger class
magnitude**, because the scored statistic is an argmax of |.|; the other lobe is stated in the
source column and is not scored. Making this rule explicit is the point — v1 simply omitted those
legs.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | **every v1 row survives byte-identically in its `shock`/`leg`/`lo`/`hi` fields** — v2 only appends a column and adds rows. Asserted mechanically by a diff of the 4-field projection | a "v2" that quietly re-reads a band is a new transcription, and would move verdicts under cover of a format change |
| P2 | the three MATLAB readers' parses are unchanged: a re-parse of v2 with each reader's own regex returns the **same (shock, leg, lo, hi) set** as v1 for every untagged row | if a reader took field 5, this row would silently corrupt the band text it prints |
| P3 | ⭐ **the class is SPLIT on the direction of the regime fan**, so the `@R0/@HY/@MCE` rows for `eps_i/gdp_pct` **cannot** carry a single AGREE sign: ECB-(RE)BASE dampens (MCE −0.38 shallower than bwd −0.68) while both FR-BDF vintages amplify (2026 VBE −0.211 → MCE −0.276 → Hybrid −0.341). D §1.1's ordering table says so in advance | if my v2 wrote one ordering as the class's, D4 would become a wall on one family's sign, which is exactly what §1.2 forbids |
| P4 | the added arms are `eps_pQ_nm` (D §2.6(6)) and `eps_tp` (D §2.6(8)) only; **`eps_pibar_au` gets NO band row** because D §2.6(7) states no class band exists | inventing a target band from "what it should be" is the cause class §7.1 forbids |
| P5 | no `.mod`, no coefficient, no pin ROW, no report regenerated; `dynare/` clean; `mod_sha1` `3f741049191c` unchanged | an instrument row that moves a model number is not an instrument row |

## VERDICT — 2026-09-12 (instrument-only; numbers from the checks below, re-runnable)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | the 4-field projection of v1 (38 rows) is a **subsequence of v2 (42 rows), 0 missing, order preserved**; the 4 new rows are exactly `eps_g/consumption_pct`, `eps_g/business_investment_pct`, `eps_g/imports_pct`, `eps_s/dwelling_investment_pct`. No `lo`/`hi` moved |
| P2 | **MET** | all three MATLAB readers parse fields 1–4 under a `numel >= 5` guard and read no later field (`equivalence_battery.m:309-320`, `class_table_probe.m:393-398`, `monetary_irf.m:722-731`), so the projection identity above **is** their parse. `p_entries.py` re-run end to end: **PASS**, `H = Q20` from the same line as before, all 4 P-entries and both NO-TICKETs unchanged; the only diff in `p_entries_report.txt` is **five echoed source strings**, no band, verdict or entry |
| P3 | ⭐⭐ **MET — and it is the row's finding** | the class does **not** agree on the fan's direction: ECB-(RE)BASE **dampens** (MCE −0.38 shallower than bwd −0.68, −44 % net) while **both** FR-BDF vintages **amplify** (2019 VAR 0.148 → MCE 0.190 → Hybrid 0.281; 2026 VBE −0.211 → MCE −0.276 → Hybrid −0.341), seven years apart. Recorded in the new `#ORDER` block from D §1.1's own ordering table ⇒ **D4's "MCE trough shallower than R0" is one family's sign, not the class's**, and 7.2 scores it as a SPLIT-CLASS DISCLOSURE, never a kill. D4's anticipation clauses stay kills — no family anticipates *less* the further ahead it sees |
| P4 | **MET, with a disclosure that changes the arm count's meaning** | `eps_pibar_au` gets a `#NOBAND` row on D §2.6(7)'s own words. ⚠ **AND `eps_pQ_nm` and `eps_tp` get SIGN-ONLY rows, no magnitude band** — D §2.6 quotes both at each source's own normalisation while the twin's are normalised on production's pin block and on +100 bp of term premium. A magnitude band across that mismatch is a fabricated number wearing a citation; sign survives a rescaling and a level does not. ⇒ **the 12 arms of driver §1.1 do not all score on magnitude: 10 do, 2 score on sign alone**, and D2's denominator is the banded cells, not the arms |
| P5 | **MET** | `check_stage.py 7.1` **PASS** (S1 scope 4 declared / 3 modified, S2 clauses `2e6547d5`, S3 snapshot 2 files == HEAD, S4 no pin row, S5 `dynare/` clean). No `.mod`, no coefficient, `mod_sha1 3f741049191c` untouched |

**Clause line:** clauses 1–5 **NOT MEASURED** (instrument-only, no battery). ⚖ **LAND.** Pins: none.
**Settles:** v2 is 42 banded rows over 7 arms + 10 `#SIGN` + 27 `#REGIME` + 4 `#ORDER` + 6 `#NOBAND`.
**New facts this row puts on the record:** (i) the regime fan is **class-SPLIT**, so D4's ordering
clause is a disclosure; (ii) two of the twelve arms have **no normalisation-comparable class
magnitude** and score on sign only; (iii) the class is **SPLIT on `eps_i/imports_pct`** (MARTIN has
imports rising, DINGO falling — D §1.1's headline disagreement), which v1 carried as a two-sided
band with no hint that the sign was contested.
**Next:** 7.2 (the scoreboard that reads this file).
