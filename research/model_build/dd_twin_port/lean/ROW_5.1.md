<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 3 (ledger 5.1) — CLASS-COMPARATOR SHOCKS: cost-push BUILT, term-premium REFUSED
Tag: L43P (PROBE-ONLY — no `.mod` change, no battery owed; the 4c-H1/L36P precedent)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/parity/shock_defs.m, dd_twin/parity/shock_base_of.m, dd_twin/probes/class_shocks_probe.m, dd_twin/probes/class_shocks_report.txt, research/model_build/dd_twin_port/lean/ROW_5.1.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.1/

## Object — ⛔ HALF THIS ROW IS REFUSED AT SPEC TIME
SYNTHESIS §7.6(1) asks for the standard shocks under three regimes, "build the cost-push and
term-premium shocks — **both constructible** once `AU_PQ_NM`'s residual and `AU_TP_GAP` are the
instruments". Scoping falsifies that for the term premium, and re-scopes "three regimes":
1. ⛔ **THE TERM-PREMIUM SHOCK IS STRUCTURALLY INERT.** `AU_TP_GAP` occurs **three times only** —
   declaration (`consumption_joint.mod:243`), name tag (`:2152`), own law (`:2153`). **No equation
   reads it**, so `res_AU_TP` reaches nothing (`financial.m:518` already asserts std 0). Missing term:
   production's `i_10y_eh = pv_i + tp + cp_gap` (`au_pac.mod:2833`) vs the twin's `AU_I10Y_GAP =
   au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y` (`:2108`) — **no `tp` term**.
2. ⚠ **"× three regimes" is an uncosted HARNESS BUILD** — `pf_monetary_irf.m`/`hyb_monetary_irf.m` are **monetary-only**; only R0 runs a shock set. And **neither new shock can ever be SCORED** — no certificate exists ⇒ class comparators, never parity legs. Both filed, not attempted.
**Delivered: the COST-PUSH shock only** — `res_AU_PQ_NM` (live: 21 references, reaching `AU_PI_IH`, `AU_PI_X`, `AU_PQ_NM_CYC`, the CPI) as a `shock_defs('class')` MODE (its own P51-A idiom).

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ `res_AU_TP` moves `AU_TP_GAP` and **no other endogenous** above a solver-DERIVED floor | any mover ⇒ I misread the reference graph, `AU_TP_GAP` has a reader, and §Object item 1's refusal is wrong |
| P2 | `res_AU_PQ_NM` moves ≥ 5 distinct endogenous above the floor | inertness contradicts the 21 references and means the price host is detached |
| P3 | after scaling, twin Q1 `100*diff(log(AU_PQ_NM))` = **+0.6649 %/q**, production's published `piQ` Q1, to < 1e-8 | ⚠ production's "1pp" is read as RESIDUAL units (`scale 1.434 = target/sigma`), so the OBSERVABLE is used — the twin's own convention (`eps_c` on `c_gdp_pk`). A miss ⇒ the residual is not linear at Q1, or the log-diff↔percent bridge is wrong (trap 5). **⛔ THIS PREDICTION IS ITSELF WRONG — see the verdict.** |
| P4 | the twin's CPI response is **positive** at its Q1–Q12 peak | negative reproduces §1.-268's price-block phase defect — a finding, not a pass |
| P5+P6+P8 | `mod_sha1` UNCHANGED at `737d70bf9331`, `dynare/` untouched; `shock_defs()` and `shock_defs('equivalence')` byte-identical to HEAD element by element; 0 of 145 equivalence legs move and `equivalence_legs.csv` stays byte-identical | probe-only — any model change, or any perturbation of an existing call site, breaks P51-A; the battery does not use the new mode, so a moved leg means it leaked |
| P7+P9 | ⭐ CONTROL: the certified side is **PARSED from `CURRENT_IRF_PINS.txt`**, never typed, and the probe FAILS if the parse misses; the object identification is printed as a DISCLOSURE | trap 3 — `eps_pQ_nm` has no `shock_index.csv` row, so the pin file is its only source. ⚠ The disclosure should have made the mismatch visible and did not (it named the wrong alternative); the verifier did |

## VERDICT — 2026-09-07 (every number from `dd_twin/probes/class_shocks_report.txt`)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐ **MET** | `res_AU_TP` moves **exactly 1** endogenous — `AU_TP_GAP` itself at 1.0000e+00 — nothing else above the derived floor 2.0e-09. **The spec-time refusal is MEASURED.** |
| P2 | **MET** | cost-push moves **219** endogenous; top `AU_COE`, `AU_KB`, `AU_KB_NM`, `AU_K`, `AU_PQ` |
| P3 | ⛔ **WITHDRAWN — the prediction itself was wrong** (finding 3); the first run met it to 4.79e-13, which is the danger. Replaced by a LINEARITY check at production's own shock size: predicted = achieved = **+1.0158812964**, err **6.59e-13** |
| P4+P5+P6 | **MET** | twin CPI peak **+0.298235 %/q @Q1** positive (§1.-268's defect absent); `mod_sha1` `737d70bf9331` entry and exit, `dynare/` clean; `shock_defs()` (n=8) / `shock_defs('equivalence')` (n=11) byte-identical to HEAD |
| P7+P8+P9 | **MET** | shock size **1 pp parsed**, never typed — the control **FIRED** on a mangled regex mid-build, erroring with no fallback; `equivalence_legs.csv` byte-identical, 0 legs moved; P9 now records the mismatch itself |

**Clause line:** clauses 1–5 **NOT MEASURED** (probe-only: no battery, no `.mod`, no pin row). ⚖ **LAND
the cost-push half; the term-premium half REFUSED and FILED.** Pins moved: none. **Settles:**
1. ⭐⭐ **THE TERM-PREMIUM SHOCK IS INERT, MEASURED NOT INFERRED** — one mover, itself. §7.6(1)'s "both
   are constructible" is **FALSE for the term premium**: the *instrument* exists, the *channel* does
   not. Missing term `+ tp` in `AU_I10Y_GAP` — **the equation row 3.1 rebuilds** (absent in all four
   model variants) ⇒ inherits Phase 3's park. Filed as row **`5.1-TP`**, blocked on 3.1.
2. ⭐ **THE COST-PUSH COMPARATOR CORROBORATES THE PHASE-3 FX GAP INDEPENDENTLY.** Prices land close
   (`pi_au` +0.2982 vs +0.3172 = **94 %**; `pi_c` **95 %**; `i_au` 82 %), output reaches 92 % but **14
   quarters late** (@Q19 vs @Q5), quantities overshoot (`ln_IB` −1.0692 vs −0.7270 = **147 %**, `ln_M`
   195 %), and **`s_gap` is 368× too small** (+0.00348 vs +1.2820) with **`ln_X` 34× too small** — the
   signature Phase 3 was opened for, from a shock that never touched the FX block.
3. ⛔⭐⭐ **AN OBJECT MISMATCH, CAUGHT BY THE VERIFIER — the row's sharpest lesson.** The first build
   normalised the twin's **non-mining** VA deflator on production's **`piQ`**, the **AGGREGATE**
   GDP-deflator inflation (`au_pac.mod:2341`; `pQ_level` `:2115` is a composite carrying `w_pq_nm =
   0.6057` on `pQ_level_nm` plus three weighted terms), whereas `AU_PQ_NM` is `pQ_level_nm`'s
   counterpart (`:2211`). It also argued the residual was unusable without production's sigma — but
   `repin_irf.m:151` says *"eps_pQ_nm is PERCENT-class (%/q), so 1pp = 1.0"*. ⇒ **normalise on the
   SHOCK SIZE, not a response**: 1pp bridged /100 to the twin's fraction-class residual, needing no
   identification at all. It under-scaled every number by 0.6649 — and **P3 passed anyway, to 1e-13**.
4. ⚠ Filed: row **`5.1-R3`** (the PF/HY multi-shock harness); neither shock can ever be a parity leg.
**Comparator bands are WARNINGS** — nothing is tuned; the 368× and 34× are disclosed, not fixed.
**Next:** `4b-M1`, `3.8C`, `5.1-TP` (blocked on 3.1), `5.1-R3`.
