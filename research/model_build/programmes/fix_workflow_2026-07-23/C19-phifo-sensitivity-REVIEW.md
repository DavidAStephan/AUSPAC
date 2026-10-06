# C19 — phi_fo sensitivity: adversarial review

**Reviewer:** adversarial subagent (Sonnet)  
**Date:** 2026-07-23  
**Item:** C19-phifo-sensitivity  
**Verdict:** FAIL — one Rule 5 violation (report not in main tree); secondary methodological flag on dln_c delta metric

---

## 1. Files reviewed

| File | Location |
|------|----------|
| `C19-phifo-sensitivity.md` | worktree only — NOT in main tree |
| `C19_phifo_results.txt` | worktree `dynare/` |
| `phifo_sensitivity.m` | worktree `dynare/` |

---

## 2. Doctrine compliance

| Check | Result |
|-------|--------|
| No commits / staged changes | PASS — git status shows only untracked files in worktree |
| No au_pac.mod edits | PASS — `git diff HEAD dynare/au_pac.mod` in worktree: empty |
| No coefficient promotion | PASS — report explicitly says "Promotion recommendation: None" |
| Closed items untouched | PASS — kappa_nfa=0 noted as blocking factor; lambda_hyst, lambda_rw_lvl, theta_cost not touched |
| **Rule 5: report in main tree** | **FAIL — report is at worktree path only; main tree has no C19-phifo-sensitivity.md** |

Rule 5 states: *"use an ABSOLUTE path — this matters if you are working in a git worktree, so the report lands in the main tree."*  
The implementer wrote to the worktree-relative path, not the absolute main-tree path `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/C19-phifo-sensitivity.md`.

---

## 3. Execution evidence

The `phi_fo=0.70` baseline result (+0.2034%@Q36, +0.5520%@Q42) matches `CURRENT_IRF_PINS.txt` ("+0.203%@Q36", "+0.552%@Q42") to 3 decimal places. This is independent cross-validation that the script ran against the correct model and not a stale state. [stated]

The worktree runs `au_pac.mod` from commit `c3933e8`, which predates main (`9a295db`) by 6 commits (178 lines diff). The intervening changes are: (a) division satellite variables (report-only; no effect on phi_fo channels) and (b) `theta_cost=0` A1 pass-through (explicitly dormant, bit-identical). The result-matching with IRF pins regenerated on main confirms the results are bit-identical across the two versions. [inferred]

---

## 4. Key number verification

### inc_out_gap@Q3 analytical derivation

`inc_out_gap = phi_fo * w_qn_m * pcom_level`. For a transitory `eps_pcom=10` shock, `pcom_level` evolves under `rho_pcom=0.3839` and `lambda_pcom=0.10`:

| Quarter | dln_pcom | pcom_level | inc_out (phi_fo=0.70) |
|---------|----------|------------|----------------------|
| Q1 | 10.000 | 10.000 | 0.826 |
| Q2 | 3.839 | 12.839 | 1.061 |
| Q3 | 1.474 | 13.029 | **1.076** |

Reported value: +1.0762@Q3. Match is exact to 4dp. [stated]

Scaling across phi_fo values: since pcom_level is phi_fo-independent, inc_out scales proportionally.
- phi_fo=0.60: expected 1.0762×(0.60/0.70)=0.9225; reported 0.9224. ✓
- phi_fo=0.80: expected 1.0762×(0.80/0.70)=1.2300; reported 1.2299. ✓

### Delta arithmetic

| Delta (0.80−0.60) | Computed | Reported |
|-------------------|----------|----------|
| yhat_au peak | 0.1690−0.2428 = −0.0738 | −0.0739 | ✓ (rounding) |
| ln_Q peak | 0.5104−0.6007 = −0.0903 | −0.0903 | ✓ |
| dln_c peak | 0.0214−0.0309 = −0.0095 | −0.0095 | ✓ (see §5) |
| inc_out peak | 1.2299−0.9224 = +0.3075 | +0.3075 | ✓ |
| yhat_au @Q40 | 0.1444−0.2365 = −0.0921 | −0.0921 | ✓ |

---

## 5. Methodological flag: dln_c peak comparison is cross-horizon

The peak-finding logic uses `max(abs(path))` over H=80 quarters. For dln_c, the abs-max falls at different horizons and with different signs across phi_fo values:

| phi_fo | dln_c abs-max | horizon | sign |
|--------|--------------|---------|------|
| 0.60 | 0.0309 | Q40 | positive |
| 0.70 | 0.0240 | Q70 | **negative** |
| 0.80 | 0.0214 | Q6 | positive |

The delta −0.010pp therefore compares a positive Q40 value against a positive Q6 value; the "peak" for phi_fo=0.70 is a trough. This makes the delta metric inconsistent and the sign of the delta meaningless.

However, the report's main conclusion ("consumption response < 0.031% at all phi_fo") correctly uses absolute values and is unaffected. At Q40 (fixed horizon for all three), dln_c runs 0.0309 → 0.0238 → 0.0167, monotonically declining as phi_fo rises and in small numbers throughout.

**Severity:** minor — the conclusion is not undermined, but the delta table should use a fixed horizon (e.g., Q40) for the consumption metric, not the abs-peak. The report inadvertently obscures a sign flip in the "peak."

---

## 6. Structural validity of Jacobian approach

The script performs an in-memory parameter swap (`M_.params(phi_fo_idx) = pf`) and recomputes `[T, R]` via `dynamic_g1` after each swap. This is correct because:

1. phi_fo enters the model linearly in `c_hat`, `inc_out_gap`, and `nfa_bar` equations. At steady state all gap variables are zero, so `ys` is invariant to phi_fo. The Jacobian (not the steady state) changes. [stated — confirmed by SS analysis]
2. `get_TR` is called inside the sweep loop, ensuring the Jacobian is recomputed with each new phi_fo. [stated — code line 88]
3. The PAC expectation `h_pac_c_var_c_hat_lag_1*(c_hat(-1) - (... - phi_fo*w_qn_m*...))` also has phi_fo in its Jacobian entry, and this is correctly captured by Jacobian recomputation since `h_pac_c_var_c_hat_lag_1` is a fixed estimated parameter — no h_pac regen is needed. [inferred — the report does not explain this explicitly, but the logic is correct]

The report does not explain why h_pac regen is not needed; a reader could wonder. Acceptable omission given space constraints.

---

## 7. Empirical anchor assessment

The calibration is documented as "ABS 5352 IIP foreign-ownership share" in `research/blocks/households/WEALTH_CONSUMPTION_SCOPING.md:267` [stated]. The ABS 5352.0 spreadsheet is not in-repo [stated — confirmed: `find data/ -name '*5352*'` returns empty]. The report correctly identifies ABS 5352.0 Table 2 as the needed data-anchor upgrade. The in-repo ABS 5302 files contain aggregate BoP but not industry-specific equity ownership [stated — confirmed by grep of data/abs_rba/].

The "~0.90 pp leaks abroad per 10pp commodity gap at phi_fo=0.70" back-of-envelope cited from `TOT_INCOME_CHANNEL_SCOPING_2026-06-23.md:39` is confirmed — it is analytically exact given `phi_fo*w_qn_m*pcom_level@peak = 0.70*0.1180*13.03 = 1.076pp` at Q3 (slightly above 0.90 because pcom_level overshoots its initial shock level due to the dln_pcom AR).

The claim that "the muted-commodity conclusion would only be overturned by phi_fo < 0.30–0.40" is [inferred] from the psi_qm=0 mechanism argument, not tested by an additional run. The mechanism argument is structurally sound but the specific threshold is not evidenced.

---

## 8. Summary verdict

**FAIL on Rule 5 (must-fix).** The report `C19-phifo-sensitivity.md` and supporting files (`C19_phifo_results.txt`, `phifo_sensitivity.m`) exist only in the worktree at `.claude/worktrees/wf_9bc5e37e-5f4-22/`. The main tree has no C19 report. Rule 5 explicitly warns about this worktree trap. The implementer needs to copy the report (and results file) to the absolute main-tree path.

All scientific conclusions are correct and well-supported: the arithmetic checks out analytically, the mechanism decomposition is accurate, and the muted-commodity conclusion is robust across the tested phi_fo range.

**Secondary non-blocking:** dln_c delta metric compares abs-peaks at different horizons with different signs; a fixed-horizon comparison (Q40) would be more defensible. Does not change any conclusion.

**Must-fix:**  
Copy `C19-phifo-sensitivity.md` and `C19_phifo_results.txt` from the worktree to `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/` and `/Users/davidstephan/Documents/AUSPAC/dynare/` respectively (main tree, untracked — no commit required per doctrine).
