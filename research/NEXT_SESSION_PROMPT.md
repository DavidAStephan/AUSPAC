# ⛔⛔ NEXT SESSION — M6 STAGE 7 **STEP G2** (the `ln_c_level` cash-flow legs, pre-registered and unexecuted), then the 32 one-hop rows, then STAGE 8. ⚖ **AND FOUR GATE ROWS ARE WAITING, ONE OF THEM ON WORK ALREADY LANDED.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin: `endo 275 (aux 63) | exo 100 | param 636`, `mod_sha1 6c6ad151a220` | repo-head: f1c94ba3 + DIRTY | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-29 -->

**Invoke in a NEW session:** *"read and implement research/NEXT_SESSION_PROMPT.md"*

Successor to **STEP G** (§1.-201), which landed three of production's four `c_hat` income-composition
tilts, **refused the fourth on a measurement**, and removed **eight 100× factors** from `fiscal`.
STEPS D/E/F/H are committed and pushed at `f1c94ba3`; **STEP G's tree is dirty and uncommitted.**
Earlier drivers remain the record: `git show f1c94ba3:research/NEXT_SESSION_PROMPT.md`.
`WORKFLOW_dd_twin_M6_STAGES_6_TO_8.md`, `WORKFLOW_dd_twin_M6_LONG_RUN.md` §0/§2/§4/§6 and
`WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md` are live — with the corrections in §2.

⛔ **READ §5 BEFORE TOUCHING ANYTHING.** Rules 18–20 are new and each one was paid for.

---

## §0.5 ⚖⚖⚖ START HERE — FOUR THINGS ARE THE PRINCIPAL'S, AND ONE OF THEM DECIDES WHETHER LAST SESSION'S WORK STAYS

| # | question | what happens if it is not answered |
|---|---|---|
| **G19** ⚖⚖ | **DO THE RATCHETS BIND OR DISCLOSE?** ⭐ **STEP G MOVED THEM: `TOTALGAP` 99 → 100, `INSIDE` 12 → 11, `shock_battery` TIER 1 MISS 12 → 14.** It was landed under the standing default **DISCLOSE** and stop-list rule 3. **If the ruling is BIND, STEP G must be reverted** — `AUSPAC_S7G_OFF=all` reproduces the pre-STEP-G behaviour exactly and the revert is one line in `consumption.m`. | the twin ships a step that made its headline ratchet worse |
| **G24** ⚖⚖ **NEW** | **IS THREE-QUARTERS OF A COMPOSITION TILT BETTER THAN NONE?** `beta_ct` is refused on a measurement (§1.-201(2)); the twin's `yh_inc_agg` loading is **−0.7265** where production's is **−1.0**, so a common income move shifts the twin's target where production's does not. The alternative is to revert all four and wait for STAGE 8a. | a disclosed asymmetry stays in the live target |
| **G25** ⚖ **NEW** | ⛔ **`ln_c_level`'s `PORT` LINE IS FALSE TODAY** (§1.-201(5)). Land **STEP G2** — pre-registered at `research/dd_twin_m6_2026-08-29/PREREG_M6_S7G2_HOST_CASHFLOW.md` — or **rule the demotion to `PARTIAL`**, which costs COVERAGE 94 → 93 and breaks Check C's ratchet (G7). | a false `PORT` line survives a third session |
| **G10** ⚖ | `DDFORM` rows can never become `PORT`, so `COVERAGE = 100 %` is unreachable as written. **Unchanged since M6 opened.** | `DDFORM` keeps adding to nothing |

⭐ **ANSWERED, NO RULING NEEDED — do not re-open:** **G22** (no second `consumption` pass: measured,
§1.-201(6)). ⚖ **WITHDRAWN: G21** — it claimed a 100× seam inside production's `b_H`; there is none,
the seam was the twin's, and the gate row was raised off an inference rather than a measurement.
⚖ **CARRIED: G2, G5, G6, G7, G12, G13, G14, G16, G18, G20, G23.**

---

## §0 STATE — verify every line. Every driver in this series has had one stale by the time it was read.

| | value | how to re-verify |
|---|---|---|
| repo head | `f1c94ba3` **+ an UNCOMMITTED STEP G tree** | `git log --oneline -1; git status --porcelain` |
| twin joint model | `endo 275 (aux 63) | exo 100 | param 636`, `mod_sha1 6c6ad151a220` | `build_joint` count line |
| Check C | **COVERAGE 94/377 = 24.9 %**; SUBST 19, PARTIAL 56, DDFORM 13, **UNADJUDICATED 195** | `check_coverage.py` |
| Check B | **MEAN(LIVE) 100.0 % / 99.9 % / sign 33-33 / missing 0** | `check_belief_fidelity.py` |
| Check F | frozen **2** (`AU_G_GAP`, `AU_PI_M`) | `check_frozen_states.py` |
| ratchets | `TOTALGAP` **100** (pin 99), `INSIDE` **11** (pin 12), **DEFECT 37, UNPORTED 63** | `check_equivalence.py` |
| guards | `B/C/D/F/L/R/S/T/V/Y` **PASS**; `X` **2 OPEN** (`S4:hpac_structural` pre-existing + **`S4:beta_ct`, seeded OPEN BY DESIGN** — a refused port is an unpaid debt, not an EXPECTED zero); `Z`(**40**)/`U`/`W` FAIL | the sweep in §5 |
| production guards | Checks **E/I/J/M/N/P**, appendix B and 4.8 all **PASS** | untouched; re-run if you touch `dynare/` |

⚠ **THE TREE IS DIRTY AND STEP G IS UNCOMMITTED. The human commits.** STEPS D/E/F/H are in at
`f1c94ba3`; the dirty tree is STEP G — three `c_hat` tilts, one measured refusal, eight 100×
factors removed from `fiscal`, and the guard/pin updates that go with them.

---

## §1 ⚖ GATES — the live rows are in **§0.5**, at the top, because one of them decides whether STEP G stays.

**G15 further discharged**: `s_bar` → STAGE 7 A/B/C → D → E → F → H → **G**; the order **7 → 8 → 6** stands.

---

## §2 ⛔⛔ MEASURED CORRECTIONS TO STANDING DOCUMENTS — read before re-scoping anything

1. ⛔⛔ **`M6_STAGES_6_TO_8.md` §3.1's acceptance clause is REFUTED** (§1.-198): the sector accounts
   are the biggest block left and were **NOT live in the twin** — 0 of 136 legs moved. ⭐ **STEP G
   turned part of that block live** (`AU_B_G` reaches `c_hat` now), so the clause is now *conditionally*
   true, for a reason the clause did not give.
2. ⛔ **`M6_STAGES_6_TO_8.md` §3.3's `nfa_gdp` blocks `wealth_gap` row is WRONG** (§1.-199).
   `kappa_nfa = 0` exactly; `wealth_gap` was never STAGE 6's and is ported.
3. ⛔⛔⛔ **THE STEP G DRIVER (mine) HAD THREE ERRORS, ALL FOUND BEFORE EDITING** (§1.-201):
   the four propensities sum to **1.0**, not 0.9800; the *"each new regressor must be a declared
   component"* constraint governs the **belief** target, not the live one; and the `consumption`↔`fiscal`
   **cycle does not bind** — `consumption.m` loads the COLD `dbase.mat`, so no history is needed and
   **G22 needs no second pass.**
4. ⛔⛔⛔ **`fiscal.mod:382`'s `[stated]` unit inference is REFUTED** and with it **G21**. Production's
   `ln_*_level` are **plain logs**; only the drift constant is %/q, and it cancels
   (`au_pac.mod:71`, `:2353`). Eight 100× factors removed. ⭐ **A gate row raised off an inference is
   not evidence** — G21 stood for two weeks on one.

---

## §3 THE WORK — in order

### 3.1 ⭐ STEP G2, AND IT IS ALREADY PRE-REGISTERED
`research/dd_twin_m6_2026-08-29/PREREG_M6_S7G2_HOST_CASHFLOW.md`, written and **not executed**.
Three LIVE legs of production's `ln_c_level` the twin's host lacks, all three states already present:
`alpha_DSR = −0.1006` on `(DSR_gap − DSR_gap(-1))/100`, `alpha_dep = +0.05` on the deposit analogue,
and `alpha_c_wb*(w_sav_T/w_sav_L)` on `diff(tr_H_real_gap(-1))`. ⭐ **`AU_DSR_GAP` and
`AU_DEP_INC_GAP` are read by NOTHING today.** ⚠ Read the prereg's §4 controls **and** rule 20 below:
its D-controls were written before STEP G measured that a faithful port can be explosive, so **run
the per-leg probes FIRST** (`AUSPAC_S7G_OFF` is the working precedent) rather than landing all three.

### 3.2 ⭐ THEN THE 32 ONE-HOP ROWS — the track that needs no ruling
A one-hop closure re-measured at the end of STEP F returned **36 rows whose every read already
exists in the twin**; STEP H took four. ⭐ **Re-measure it — STEP G added readers, and the closure
moves when readers move** (rule 18). The next clean cluster is `supply`'s labour/potential objects:
`u_star_gap` `:2714`, `lfp_star_gap` `:3450`, `dln_h_star` `:2720`, `ln_pot_trend` `:2476`.
⛔ **NOT `dln_lambdaN` `:2673` or `ln_lambdaN_LR` `:2667`** — the twin's `AU_PROD_TR` is measured
trend labour productivity where production's `ln_lambdaN` is labour-augmenting technical progress;
porting them adds **SUBST, not COVERAGE**, and re-litigates a settled substitution.
⛔ **NOT `dln_pop_bar` `:3333`** — already correctly present (§1.-199).
⛔ **NOT `b_g_gap`, `b_s_gap`, `b_yhat_dw_gap`, `b_yhat_us`** — the insulated belief VAR, STAGE 8a.

### 3.3 ⛔ WHAT STAYS BLOCKED IN STAGE 7 — do not re-open
| blocker | blocks | class |
|---|---|---|
| `i_10y` **LEVEL** via `wacc` (74.94 %) | `uc_k`, `rp_k`, `cg_k`, the corporate credit chain | ⛔ **CLOSED RULING** (R-B3), `PARTIAL` permanently |
| the `b_*` belief-VAR states | `pv_yh`, `pv_r_lh_gap` ⇒ `dln_c_star_bar`, `ln_C`, `dln_ih_star_bar` | **STAGE 8a** |
| `pQ_level_nm` / `p_IB_level` + the seven absent deflator LEVELs | `rp_k`, `pi_c` | ⛔ **spine-blocked** (§1.-193) |

⭐ **`pv_yh` is now the blocker that matters most**: it is the reason `c_hat` stays `PARTIAL` **and**
one of the two named reasons `beta_ct` could not be carried. STAGE 8a is no longer just a coverage
step — it is what would let G24 be re-tried.

### 3.4 THEN STAGE 8 (`M6_STAGES_6_TO_8.md` §3.2, 84 rows), THEN STAGE 6 (36 rows, mostly spine-blocked).

---

## §4 ⭐⭐⭐ THE PROGRAMME'S DOMINANT ERROR CLASS, NOW MEASURED SIX TIMES — READ THIS BEFORE SCOPING

> **`coverage_inventory.csv`'s `blocker` column is parsed from equation TEXT and does not read
> coefficient VALUES. It fails in BOTH directions.**

| # | case | text says | the VALUE says | cost / gain |
|---|---|---|---|---|
| 1 | `i_lh` (`STAGE7_SCOPING.md` §2) | blocked by `i_10y` | `omega_lh = 1` ⇒ leg is ×0 | freed the whole housing block |
| 2 | `ph_eq` (§1.-196) | a 5-row simultaneous block | `beta_phy = beta_phuc = beta_rent_ph = 0` | became a 3-row chain |
| 3 | ⛔ **STEP E's own P1** (§1.-198) | `b_N`/`w_N`/`yf_N` read `i_N` ⇒ PARTIAL | `w_N_ss = 0` ⇒ ×0 ⇒ PORT | **killed a pre-registered prediction** |
| 4 | ⛔ **driver §3.3** (§1.-199) | `nfa_gdp` blocks `wealth_gap` ⇒ STAGE 6 | `kappa_nfa = 0` | **a row was in the wrong STAGE** |
| 5 | `dln_ib_star_bar` (§1.-199) | reads `yhat_au` | `lambda_hyst = 0` | identically zero; PORT |
| 6 | `dln_ih_star_bar` (§1.-199) | 3 legs blocked | `lambda_hyst = 0` kills 2 | blocked on **one** leg |

⭐ **AND THE RULE THAT FOLLOWS, which STEP F used to predict its split EXACTLY (+11, as
pre-registered):**

> **`PARTIAL` propagates to a reader ONLY when the upstream difference is NON-ZERO.**
> `BLR_hat`/`DSR_gap` read the `PARTIAL` `AU_I_LH` and are **PORT**, because `omega_lh = 1` makes
> that object numerically identical to production's. `i_dep` reads `i_10y` at a genuine
> `1 − omega_dep = 0.30` and is **PARTIAL**, and it propagates to `dep_inc_gap`.

⭑ **And its companion, §6 trap 11's boundary:** write a structural zero **OUT** when both objects
exist (`b_N`, `dln_ib_star_bar`, `alpha_wtH_u`); **DROP** it only when one cannot exist
(`i_lh`'s `i_10y` LEVEL, `wealth_gap`'s `nfa_gdp`) — and a dropped leg makes the row `PARTIAL`.

---

## §5 ⛔ HOW TO RUN — rules 18, 19 and 20 are new, and each one cost a battery or a false result

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B   ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                  ~20-60 min
python3 dd_twin/aux/check_frozen_states.py --negative     # NOTE: --negative, not --neg
python3 dd_twin/aux/diff_legs.py <before.csv>             # LEG VERDICTS, never totals
```
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done
```

1. ⛔⛔⛔ **NEVER LAUNCH A BATTERY DETACHED.** Poll for `dd_twin/<TAG>.done` — the token, not the exit code.
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** Snapshot `parity/equivalence_legs.csv` first and check the after-image's mtime is newer before believing any diff.
3. ⛔⛔⛔ **A `.done` TOKEN CAN OUTLIVE ITS OWN RUN.** It is evidence only if **NEWER than `<TAG>_pilot.log`**.
4. ⛔⛔⛔ **`pgrep -x MATLAB_maca64` IS NOT A "IS IT FINISHED" TEST** — `run_step.sh` launches MATLAB **seven times sequentially**, so the pid rotates and a young pid means a new STAGE, not a new run. **FRESH TAG per launch.**
5. ⛔ `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS block. A `build_dbase.m` change needs the full pilot.
6. ⭑ **ONE MATLAB AT A TIME** — guards, greps and adjudication are MATLAB-free and belong **off** the critical path. ⭐ STEP F cleared four guard failures and drafted two documents inside one battery's wall-clock.
7. ⭑ **Judge by report tokens, not exit codes** — and **diff the whole token block against the previous run's `.done`**. STEP E's only difference from `S7D6` was a `1.299e-15 → 1.181e-15` PF `relres`; STEP F's were **two** — a PF absolute `2.910e-11 → 2.183e-11` (machine noise) and `dwelling_block_report.txt` finally ending on a real token instead of prose (rule 16, an improvement).
8. ⚠ A `tail -1` token summary can capture a partial read.
9. ⭑ **Run the tree TWICE at every stage boundary** and record both.
10. ⭑ A stage with no model change needs no battery — say so rather than running one for form.
11. ⭑⭑ **`dyn_ols` PARSES THE `.mod`**, so a new regressor is a new `dyn_ols` dependency. Build histories **ABOVE every `dyn_ols` call** in that file — in `fiscal.m` that means above line 17, not merely "early".
12. ⭑⭑ **Write a difference as TWO ADDITIVE REGRESSORS sharing one parameter**, never `p*(A − B)`. ⭐ STEP G is four such differences sharing one `yh_inc_agg`.
13. ⛔⛔⛔ **IN `zsh` AN UNMATCHED GLOB IS A HARD ERROR AND WILL KILL AN `&&` CHAIN SILENTLY.** **Verify a launch by its ARTEFACT** (`<TAG>_pilot.log` exists **and** MATLAB is up), never by your own echo.
14. ⛔⛔⛔ **THE `blocker` COLUMN IS TEXT, NOT VALUES — SIX CASES, BOTH DIRECTIONS.** See §4. Treat it as a hypothesis generator and **read the coefficient before acting on it.**
15. ⛔⛔ **NEW — THE PORTABILITY-CLOSURE METHOD IS UNDER-DESCRIBED IN `STAGE7_SCOPING.md` §1 IN *THREE* WAYS, NOT ONE.** Reimplementing from that text returns **22** where the right answer is **53**. You need: (a) collapse SCCs first; (b) measure twin availability for **NON-SHOCK** exogenous names only — **a shock is DECLARED at port time, not found**, and §1's own count of 8 is the non-shock ones; (c) **normalise underscores** when matching (`pi_w_gap` → **`AU_PIW_GAP`**, not `AU_PI_W_GAP`). ⭑ `iad` is a **ninth** non-shock exogenous name absent from §1's list, and it IS present.
17. ⛔⛔⛔ **NEW, AND IT COST STEP H A WHOLE BATTERY — A BLOCK CHECK CAN PASS ON A *WARM* DBASE WHILE THE FULL PILOT DIES ON A *COLD* ONE.** `run_block_check.sh` loads `dbase_updated.mat` from the PREVIOUS run (rule 5), so a read of a series an EARLIER block creates **succeeds in the block check and fails in the pilot**. STEP H read `dbase.AU_I_AU` from above the block that creates it; the block check passed, the battery died at PILOT step 4b and took `PILOT`/`PHASE ATTRIBUTION`/`EQUIVALENCE` with it. ⭐ **A GREEN BLOCK CHECK IS NOT EVIDENCE THAT THE PILOT WILL RUN.** And it is the same warm-vs-cold hazard that makes option (D) unacceptable in §3.2 — it arrived unprompted, one step later.
16. ⛔⛔ **DO NOT APPEND A REPORT SECTION BELOW A BLOCK'S FINAL TOKEN.** `run_step.sh` reads every report with `tail -1`, so an appended section makes the token invisible to the summary — a self-inflicted stale-artefact. **Re-emit the token last** (STEP F does this in three blocks), or insert above it.

18. ⛔⛔⛔ **NEW — A `.mod` FIX WITHOUT ITS `.m` REPLICATION COSTS A WHOLE BATTERY, AND WALL 1 IS WHAT CATCHES IT.** STEP G4 removed six factors from `fiscal.mod` and left them in `fiscal.m`'s MATLAB replication; the pilot died at `WALL 1 replication worst = 6.742e-04 on AU_U_GAP` (wall 1e-6) — twenty minutes in. ⭐ **The `.mod` and the block's `.m` are TWO ENCODINGS OF ONE EQUATION SET.** Every equation edit is two edits. `fiscal.m`'s CONTROL **E1/E1b** now greps both files inside the block; write the equivalent for any block you touch.
19. ⛔⛔⛔ **NEW — RULE 2's REAL FAILURE MODE IS A PROBE THAT ABORTS *AFTER* THE BLOCK HAS WRITTEN ITS ARTEFACTS.** A negative-control run died on an undefined variable in the report section, i.e. *after* `consumption` had already re-cherrypicked; `pilot_gate_report.txt` and `monetary_irf_report.txt` still read `ALL PASS` **with numbers bit-identical to the previous run**, which is precisely what made them look like a real result. ⭐ **Check the after-image's mtime against the run's START, every time — and treat "bit-identical to the last run" as a STALENESS signal, not a finding.** And: **a control that cannot survive its own probe is not a control** — compute a control's quantities OUTSIDE any switch that can disable it.
20. ⛔⛔⛔ **NEW, AND IT IS THE STEP'S BIGGEST LESSON — A FAITHFUL PORT OF PRODUCTION'S OWN COEFFICIENT CAN BE EXPLOSIVE IN THE TWIN, AND ONLY A PER-LEG PROBE TELLS YOU WHICH ONE.** STEP G wired four tilts production-verbatim; three pass every wall and the fourth (`beta_ct`) alone drives consumption to −27.64 % @Q60 and stops `tot_parking`'s no-shock baseline solving. The cause is not the coefficient but **what the twin substitutes on the other side of the equation**. ⭐ **Wire a multi-leg port behind a documented per-leg switch from the start** (`AUSPAC_S7G_OFF` in `consumption.m` is the working precedent) — the four probes that attributed this cost ~10 minutes; the batteries that failed to attribute it cost five.

---

## §6 ⚖ OPEN FOR THE PRINCIPAL — the live four are in **§0.5**; these are the rest

1. **G10, the definition of done.** `DDFORM` can never be `PORT`, so `COVERAGE = 100 %` is
   unreachable as written. Unchanged since M6 opened.
2. **G20 — `tau_GST_gap`'s unit class inside production** (six FRACTION readings to two PERCENT).
   Ported verbatim and unit-covariantly; M8. ⚠ **Its former sibling G21 is WITHDRAWN** — it was
   raised off an inference and the measurement refutes it (§1.-201(3)). Treat G20 the same way
   before acting on it: **measure, do not infer.**
3. **G23 — the one-lag seam in the live consumption target.** Production lags every `c_hat`
   regressor; the twin's pre-existing gap legs are contemporaneous while STEP G's four are at `(-1)`.
   API-forced on the BELIEF target, inherited by mirroring on the LIVE one. A live change with IRF
   consequences; not taken inside a port step.
4. ⛔ **CHECK W IS NOT RE-FROZEN, DELIBERATELY — three unattributed token regressions**
   (`pf_monetary_irf`, `tot_parking`, `PF BATTERY: ABORTED`). STEPS E, F, H **and G** all confirmed
   the three UNCHANGED and added none. Re-freeze only together with an adjudication of all three.
5. ⭐ **WIRE `cp_gap` INTO `AU_I10Y_GAP`?** Production's `i_10y_eh = pv_i + tp + cp_gap` (`:2833`)
   where the twin's object is the analogue of `pv_i` alone. A genuine fidelity gain **and** a LIVE
   change with IRF consequences. ⚠ **STEP G raises the stakes**: `AU_CP_GAP` is downstream of
   `AU_B_G`, which STEP G made live, so this is no longer an isolated wiring question.
6. **G16's data search** — ABS 5204 T45/46, or GOS by industry, to complete the income approach.
   **Worth ~85 equations**; a human with a browser closes it. ⛔ **Do not proxy.**

## §7 ⛔ TRAPS — `M6_STAGES_6_TO_8.md` §6 items 1–16 and earlier drivers' 17–30 are binding. **31–33 are new.**

24. ⛔⛔⛔ **A ZERO COEFFICIENT MAKES A ROW PORTABLE, AND A TEXT-LEVEL DEPENDENCY SCAN CANNOT SEE IT.** §4, six cases. Its converse is trap 11's boundary: write the zero OUT when both objects exist, DROP it only when one cannot — and a dropped leg makes the row `PARTIAL`.
25. ⛔⛔ **A PORTED BLOCK CAN BE COMPLETELY FAITHFUL AND STILL CHANGE NOTHING — CHECK THE READER GRAPH *BEFORE* PREDICTING.** STEPS E and F ported **50 equations** at 1e-12 fidelity and moved **zero** of 136 legs, because nothing in the twin reads them. ⭐ **The five-minute grep — "is any of these names read by an existing twin equation?" — belongs in every pre-registration**, because it decides which instruments *can* move and therefore which predictions are falsifiable at all. It is also what licensed the sharper claim: a sink is **block-triangular**, so the prediction was "bit-identical", not "same verdicts".
26. ⛔⛔⛔ **NEW — A CONTROL WRITTEN IN THE SAME SITTING AS THE CODE IT GUARDS IS NOT YET EVIDENCE.** STEP F's CONTROL C3 **aborted the block twice, and was wrong both times in a different way**: first the CRITERION (a slope ratio is a poor proxy for stationarity), then the NEGATIVE CONTROL (de-trending by the mean leaves the slope unchanged up to floating point, so a strict `<` was a knife-edge that tripped on rounding). ⭐ **A negative control must fail for a STRUCTURAL reason, never a numerical one.** Third guard this programme has had to fix by running it.
27. ⛔⛔ **NEW — A NAME MATCH IS STILL THE MOST EXPENSIVE MISTAKE AVAILABLE, AND THE THIRD ONE ALMOST LANDED.** `business_inv.mod` already carried `AU_DLN_IB1 = diff(log(AU_IB_NM(-1)))` — the **NON-MINING** lag — where production's `dln_ib_1` lags the **AGGREGATE**. Ported as `AU_DLN_IB_AGG_L1`. ⭑ After `q_market_exag` and `AU_DLN_IB1`, assume every plausible-looking existing name is a different object until you have read its equation.
28. ⛔⛔ **NEW — WHEN PRODUCTION'S OBJECT IS STATIONARY AND THE TWIN'S IS A RAW TRENDING LEVEL, THE COUNTERPART IS THE EC GAP AGAINST THE BLOCK'S OWN O-TARGET — AND YOU MUST MEASURE HOW WELL IT DE-TRENDS.** STEP F's `ln_c_level`/`ln_ih_level` seams. `log(AU_HH_COR) − AU_HH_OCOR_L` works well (sd 0.2725 → 0.0427); **`log(AU_IH) − AU_IH_O` only 1.7×, with ~2.3 sd of residual drift**, because `AU_IH_O` is an ESTIMATED dd-target where production's `ih_hat` is a stationary PAC target. ⇒ `wealth_gap`'s housing-quantity leg carries more low-frequency content in the twin than in production — **a disclosed limit, one of its two grounds for `PARTIAL`**, not a defect to hide.

29. ⛔⛔ **NEW — WHEN A CONTROL SAYS "INERT", THE FIX MAY BE TO *INVERT* THE CONTROL, NEVER TO RELAX IT.** STEP H gave four rows the same *must-fail-if-inert* control; `AU_TP_GAP` returned `std = 0.000e+00` and aborted the block. **Both of `tp`'s drivers are dead on history in the twin** — `beta1_tp = 0` (Check J's founding case) and `AU_USTP_GAP` identically zero by its own pin, which literally names `tp` as its reader. ⇒ tp inherits the *"only a shock can open it"* status and its history is legitimately zero; the assertion now runs the OTHER way (`< 1e-12`), naming which upstream zero would have to change. ⭑ **What makes that defensible rather than a loosened test is trap 21's distinction: the zero is DERIVED FROM TWO INDEPENDENTLY ADJUDICATED ZEROS UPSTREAM.** A zero on a state that genuinely moves is still a failed port, and the other three rows kept their `> 0` controls.
30. ⛔⛔⛔ **NEW — RULE 2 IS NOT A FORMALITY; IT IS THE ONLY THING BETWEEN YOU AND REPORTING AN ABORTED RUN AS A PASS.** After STEP H's pilot aborted, `diff_legs.py` returned *"no leg changed — IDENTICAL"* and `pilot_gate_report.txt` still read `ALL PASS` — **both from artefacts the aborted run never rewrote.** ⭐ **Check the after-image's mtime against the run's START TIME, every time, before believing any diff.**

---


31. ⛔⛔⛔ **NEW — THE READER GRAPH MUST BE RE-MEASURED AFTER EVERY STEP THAT ADDS A READER.** Trap 25 says check the reader graph before predicting. STEP G shows the sharper form: I called six equations "sinks" **quoting STEP E's own measurement**, and `AU_B_G` had four readers and reached the live `c_hat` — *because STEP G had just opened that path*. A sink is a property of a graph, and a port changes the graph. ⭐ Count readers in `consumption_joint.mod` at the time you make the claim, not at the time someone else made it.
32. ⛔⛔ **NEW — A GATE ROW RAISED OFF AN INFERENCE IS NOT EVIDENCE.** G21 stood for two weeks as "a 100× seam inside production", reasoned from a unit inference that production's own declaration comment refutes in one line (`au_pac.mod:71`). It cost a real 100× in the twin, in eight places. ⭐ **Before deferring a seam to M8, spend the five minutes to read the object's declaration.** G20 is the remaining row of this shape.
33. ⛔⛔ **NEW — "BIT-IDENTICAL TO THE PREVIOUS RUN" IS A STALENESS SIGNAL BEFORE IT IS A FINDING.** A probe that changes a live coefficient and returns numbers identical to 16 significant figures has almost certainly not run. Check the mtime first; only then reason about the model. (Rule 19.)

## §8 WHAT IS **NOT** IN THIS PROGRAMME
⛔ No re-estimation (G5; that is M8). ⛔ **No ratchet re-pinned, in either direction** (G7).
⛔ **Production (`dynare/`) is READ-ONLY: never run, never written.** ⛔ No object substituted for a
missing one. ⛔ Tier C of the non-market block stays out (G12). ⛔ **CLOSED ITEMS ARE NOT
RE-LITIGATED** — `i_10y`/`i_10y_eh` (R-B3), `kappa_nfa = 0`, `lambda_hyst = 0`, `a_to_stamp = 1.50`,
`theta_cost = 0`, `beta_s_tot = 0.0003`, the insulated belief VAR, the hand-rolled m=1 MCE recursion.

## §9 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a)
with predictions, kill clauses and **a control shown to FAIL** — ⭐ **and check the proposed test
CAN move before you pre-register it.**
**Record a kill as fully as a landing.** ⭐ STEP E's P1 was killed by its own adjudication and the
adjudication was **not** tuned back to fit; STEP F then predicted the same split **exactly**,
because the kill had been converted into a stated rule (§4). *That is what a kill is for.*
**Report what got WORSE as prominently as what improved. When a measurement refutes something
published — including in this document, and including something you wrote yourself last session —
WITHDRAW IT IN THE RECORD** (§2 item 3 is mine).
⭑ **And do not stop for anything not on the stop list** (`M6_LONG_RUN.md` §2).
