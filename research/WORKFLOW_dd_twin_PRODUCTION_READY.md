# WORKFLOW — dd-twin PRODUCTION READY

<!-- repo-head at writing: 1cc38a7e | written: 2026-08-31 | supersedes the §3 queue of the 2026-08-31 NEW_SESSION_PROMPT vintages; the FULL_FIDELITY_PORT workflow's M-numbering is retired with COVERAGE work folded into M7 here -->

**THE STANDING MULTI-SESSION PLAN.** A session driver (`NEW_SESSION_PROMPT.md`) executes one
or a few milestones of this workflow and rewrites itself for the next session; this file holds
the mandate, the full milestone ladder, the acceptance tests, and the exit checklist. Update
the milestone table's status column as milestones seal; do not renumber.

## THE MANDATE (the principal's rulings, verbatim anchors)
1. **The product**: a production-ready dd-form twin with a PF solver, ECB-BASE style — *"a
   working twin … way more important than irf matching production, maybe production has
   errors!"*
2. **The fidelity doctrine**: *"to the degree possible, replicate production however, we
   should not be afraid of making changes where we think there are technical or economic
   reasons for changing them."* Every deviation is pre-registered, measured, and carries the
   ruling that licenses it.
3. **The BGP requirement** (2026-08-31): *"a balanced growth path where everything is growing
   at our assumed pop+prody rates … (to a very small degree of precision) growth in potential
   is the same as growth in value-added is the same as the growth in expenditure."* The
   acceptance instrument is `dd_twin/probes/bgp_coherence_probe.m` (armed 0.05 %/q on the
   economy pair; the sector leg arms at M2).
4. **The 2026-08-31 authorization** (see NEW_SESSION_PROMPT §"THE AUTHORIZATION"): the R2
   closure at full strength with the one-leg band cost accepted and the two ratchets re-pinned
   (the single sanctioned pin move); trend-ON terminal PE; BGP3 instrumented-then-scoped.

## THE DISCIPLINE (unchanged, every milestone)
Pre-register (predictions, kill clauses, a control shown to FAIL) → edit → `run_step.sh <TAG>`
→ wait on the `.done` token, read the ABORT lines first → score EVERY prediction, misses as
fully as hits → `diff_legs` (verdicts, never totals; adjudicate every sign flip individually)
→ guard sweep → tallies (Check U will name what went stale; the S02 dimension sentence moves
in the SAME commit as any dims change) → register entry → memory. Kills are recorded and
reverts verified bit-identically (`R2REV` is the worked example). `dynare/` is READ-ONLY.
`theta_dem` stays locked. No pin moves outside milestone M2's authorized act.

## THE MILESTONE LADDER

| # | milestone | acceptance test | status |
|---|---|---|---|
| **M1** | **Trend-ON terminal PE** — phase-2's PESTAR derived on the trend-ON baseline; the trend-off spiral retired; pinned PF legs re-recorded citing the authorization | PF battery completes 0 aborts; every host classifies unambiguously (< 0.45·gap); the negative control (trend-off derivation) still fails; PF-side reports current again | **OPEN — the driver's P1** |
| **M2** | **The demand→potential closure, re-landed** — `au_binv_ylev = 0.05/w`; the ONE authorized re-pin of TOTALGAP/INSIDE with the ruling quoted; W3 park t½ scored 30–80 q (one resize licensed) | park DECAYS (ratio Q190/Q50 < 1); regression confined to the predicted set (eps_c/business-inv + two near-zero govt flips); ratchets re-pinned once, dated | **OPEN — the driver's P2** |
| **M3** | **The sector triple closed** — sector-VA coherence wedge shrinks post-closure; the sector leg's wall armed at measured×3 | `bgp_coherence_probe`: WALLS PASS on BOTH pairs | **OPEN — the driver's P3** |
| **M4** | **§3C exhibits** — `pf_monetary_irf` DIRECTION (8/8 outside band; the frozen record shows it once passed) and W3e's AU_PQ/AU_IB_NM jumpers, diffed against `dd_twin/parity/frozen_parity_record/` ON THE POST-M1 MODEL (the record is an older model — a lead, not a target) | DIRECTION leg passes or the miss is attributed to a named, ruled cause; W3e adjudicated | OPEN |
| **M5** | **Check W re-frozen** — the principal re-freezes the parity record once M4 resolves | Check W PASS | OPEN (principal act) |
| **M6** | **Check Z's standing debts** — the 36 findings: retire the stale pin lines it names, adjudicate the OPEN/UNPINNED defect rows in `equivalence_pin.txt` (OPEN or a rule that fixes each), incl. the disclosed `consumption-remainder 1→2` | Check Z PASS or every finding carries a dated adjudication | OPEN |
| **M7** | **Porting resumes** (background throughout) — COVERAGE 121/377, ceiling ≈49 % without the non-mining VA deflator (ABS does not publish one); 63 of 139 unadjudicated rows reachable; the `piQ` ruling settles 4 rows at once | COVERAGE ratchet climbs; every port sealed by its block battery | BACKGROUND |
| **M8** | **BGP3** — the remaining production-0.75 seams (gov-capital chain `AU_K_G_G`/`AU_YSTAR_NMK_G`, fiscal discount `exp(−(g_y+π)/100)`, dwelling KDWG), scoped from what the coherence probe measures AFTER M2/M3 | either aligned to g_y* with the paired history treatment, or measured second-order and disclosed | INSTRUMENTED |
| **M9** | **The teardown segfault** — MATLAB exits 137 ~3 s after `run_pf_gates_only` writes its report; time-boxed diagnosis (≤1 session-hour), else accepted in writing under the report-token doctrine | diagnosed, or a dated written acceptance | OPEN |
| **M10** | **Re-estimation phase opens** — *"recreate production first, then we re-estimate as we go"*: with the structure sealed, revisit the ported speeds/companions against the twin's own data; the §2A-class specification questions (production's own parked gap) become estimation questions | the principal opens it; out of scope until M1–M6 seal | PARKED |

## THE EXIT CHECKLIST ("production ready" — do not declare it without all of these)
1. Every structural wall passes (W3e and `tot_parking` T7 are the open ones; M2 is expected
   to move T7 — re-measure, and if it still fails, §1.-103's option A wall gets its own
   adjudication with the launch-disequilibrium residual priced).
2. Every ratchet at pin, or re-pinned under a quoted principal authorization (M2's is the
   only one issued).
3. Guards A–Z green or OPEN with dated adjudications (X's 2 are OPEN by design).
4. The BGP coherent — the coherence probe's BOTH pairs walled and passing; every deviation
   from production carries its ruling.
5. `documentation/rdp/sections/S02_overview.tex` current — dims move in the same commit,
   tallies refreshed whenever Check U names them.
6. Reproducibility — M9 closed; the battery 0-abort on a clean checkout.

## STANDING HAZARDS (the short list; the long one is the driver's §5 + DEEP_PUSH §5-§7)
- The `.done` token block's abort lines are the truth; head tokens can be stale.
- PF-side reports are only as fresh as the last COMPLETED PF battery — check run stamps.
- A guard firing on a ruled change is the guard working: upgrade, never delete.
- Verify control regexes OFFLINE before a battery; nested parens ate one run.
- Two derivations of "one" rate (trap 32) — unify the read if it ever binds.
- `pf_solve_fp` converges to tolerance: read the SPLIT, not the third decimal.
