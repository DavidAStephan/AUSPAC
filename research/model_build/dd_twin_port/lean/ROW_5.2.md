<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 9 (ledger 5.2) — THE D-STYLE CLASS TABLE ACROSS THREE REGIMES (probe-only)
Tag: L48P (PROBE-ONLY — no `.mod` change, no battery owed; the 4c-H1/L36P precedent)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/probes/class_table_probe.m, dd_twin/probes/class_table_report.txt, research/model_build/dd_twin_port/lean/ROW_5.2.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.2/

## Object
§7.6(2): the twin's D-style table with class bands, **every OUTSIDE carrying a cause, never tuned**. R0
already scores against `class_bands.txt` inside `equivalence_battery.m`; PF and HY became scorable at
§1.-347/-349 and §1.-350 fixed what may be quoted. This row assembles the three.
⭐ **USE `shock_legs.m`, NOT A SECOND LEG MAP** — the certified-column → twin-object map "in ONE place".
My PF/HY probes carry an **ad-hoc 11-leg map in another namespace**, and hand-mapping it onto the
certified legs is how an object mismatch enters (§1.-345 was one, and `shock_legs.m:20-30` had recorded
its cause before I found it independently).
⛔ **INHERITED CONSTRAINTS, NONE NEGOTIABLE:** inner window **Q1–160 only** (§1.-350); **boundary argmax
is not a peak** (trap 4); PF/HY publish as **DIFFERENCES with the baseline disclosed**, level exhibits
BLOCKED (R9-P); bands are **WARNINGS computing no flag**; a y/y band **never** goes on a q/q leg.
`eps_c`/HY and `eps_pQ_nm`/PF are ABSENT cells, not filled.
⭐⭐ **THE CAUSE COLUMN IS THE RISK.** Six times this session I attached a story a number could not
carry. So **a cause may ONLY be a CITATION** and every OUTSIDE without one prints **UNATTRIBUTED**;
inventing a mechanism is the offence. ⚠ *(Insufficient — see verdict finding 2.)*
## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1+P2 | ⭐⭐ legs come from **`shock_legs`** with the R0 leg set **identical** to the battery's, and the R0 column **reproduces `equivalence_report.txt`'s standing CLASS BANDS block** (same numbers, same verdicts) | a second leg map is how two instruments drift apart. And R0 is already scored: if my assembly disagrees with the battery on the one regime that has an answer, the PF/HY columns cannot be trusted either |
| P3 | every quoted extremum is an argmax over **Q1..160**, and any leg whose argmax lands on 160 is flagged **BOUNDARY, not a peak** | §1.-350 licenses the inner window only; trap 4 forbids quoting an edge |
| P4 | ⭐⭐ **ZERO invented causes**: every OUTSIDE carries a citation or reads UNATTRIBUTED | a plausible-sounding cause with no citation is the seventh over-claim, and the one that would reach the RDP |
| P5+P6 | no tune/pin/wall, `mod_sha1` `737d70bf9331`, `dynare/` clean, 0 of 145 legs move; and ⚠ **MEASURED**: per regime how many legs are scorable and **why each unscorable one is not** | class bands compute no flag, so this row must move nothing; and a table that silently omits legs overstates its coverage — the gaps are a result |## VERDICT — 2026-09-07 (numbers from `dd_twin/probes/class_table_report.txt`)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET** | the leg set is `shock_legs.m`'s own `LEGS(:,1)` (**16 legs**), and every leg parsed from the standing report is a member — no second leg map |
| P2+P3 | ⭐⭐ **MET, with two disclosures** | R0 reproduces the standing block **35/35, 0 mismatches**; ⚠ **1 row skipped, now disclosed** (`eps_i/…@RBA`) — *a skipped row is not a matching row* — and the R0 value sits at the **certificate's** argmax quarter (battery convention), now labelled `(cert-q)`. Every PF/HY extremum is an argmax over **Q1–160 only**, boundary argmaxes **flagged: 21 (PF), 17 (HY)** — flagged, **not withheld**, so "never quoted" would be false |
| P4 | ⭐⭐ **MET after TWO corrections, both before landing** | **33 INHERITED** · **7 OPPOSED** · **24 TWIN-OWN CITED** · **0 UNATTRIBUTED** · **0 SPLIT-UNKNOWN** · **0 INVENTED** |
| P5+P6 | **MET / MEASURED** | `mod_sha1` `737d70bf9331`, `dynare/` clean, three pins byte-identical, 0 of 145 legs move; coverage **R0 165/166, PF 150/166, HY 150/166**, every gap named |

**Clause line:** clauses 1–5 **NOT MEASURED** (probe-only). ⚖ **LAND.** Pins: none. **Settles:**
1. ✅ **§7.6(2) DELIVERED: ONE D-STYLE TABLE, 16 CERTIFIED LEGS × 12 ARMS × 3 REGIMES, BANDS AS
   WARNINGS** — no flag, token or pin, nothing tuned. R0 validates against the standing block **35/35**,
   which licenses reading PF and HY beside it; legs come from `shock_legs.m` so it cannot drift.
2. ⛔⭐⭐⭐ **THE CAUSE COLUMN WAS WRONG TWICE, AND THE SECOND ERROR WAS THE MORE DANGEROUS.** *(a)* The
   first build cited `equivalence_legs.csv`'s `why` for all **64** OUTSIDE verdicts — but that column
   answers **twin vs CERTIFICATE** while a class band asks **twin vs REFERENCE MODELS**, and it produced
   `exports_pct` OUTSIDE with the cause *"inside the certificate band"*. **A citation always available
   discriminates nothing.** I caught that one. *(b)* Its replacement — production also OUTSIDE ⇒
   INHERITED — **had no SIDE test, and the verifier caught it**: both can be outside on **opposite
   sides**, e.g. `eps_s/policy_rate_ann_pp` twin **+0.2088 ABOVE** against production **−0.3615 BELOW**,
   signs differing, labelled "the twin reproduces production". ⇒ INHERITED now requires **same side AND
   same sign, computed from the band**; **7 cells** re-class to **OPPOSED — twin-own of the worst kind**
   — and INHERITED falls **40 → 33**. ⚠ Row 5.3 consumes this column, so the over-count would have
   propagated into its ticket/stage split.
   *(c)* Also corrected: `find_cause` is keyed on (shock, leg) only, so PF/HY misses cited R0's parity
   `why` — the same category error one level down; those now print **REGIME-UNSPECIFIC**.
3. ⚠ **COVERAGE 150/166 UNDER PF AND HY, EVERY GAP A NAMED REFUSAL** — `eps_pQ_nm`/PF (§1.-347),
   `eps_c`/HY (§1.-349), `eps_pop_bar` A (structural-zero) — **ABSENT with the reason**, never a number.
4. ⭐⭐⭐ **EIGHTH OVER-CLAIM, AND THE FIRST WHERE MY OWN FIX INTRODUCED THE NEXT ONE.** I caught (a)
   unaided, then replaced it with (b), which asserted "reproduces production" from a test that never
   looked at which side of the band each sat on. ⇒ **a correction is a new claim and needs its own
   check** — a fix inherits none of the scrutiny that found the original.
**Next:** `5.3` (misses → tickets and twin stages; this table's INHERITED/OPPOSED/TWIN-OWN column is its input), `5.6e`, `5.6f`, `4b-M1`, `3.8C`, `M10`.
