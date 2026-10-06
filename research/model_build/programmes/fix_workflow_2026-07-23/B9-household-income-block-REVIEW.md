# Adversarial review — B9 household income-gap block

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-23
**Verdict:** FAIL (narrow, fixable — core estimation is sound; a self-contradicting sign note in the delivered `results_household_income_block.txt` must be corrected)

---

## What was checked

- Read report, estimator (411 lines), results file (80 lines).
- `git diff` on all named files and on `dynare/au_pac.mod`.
- Cross-checked model equations and calibrated line numbers in `au_pac.mod`.
- Verified units doctrine against `au_pac.mod:1129` (the `beta_u=64.4` rescale note).
- Confirmed data-series presence and manifest membership.
- Could NOT re-run MATLAB (`matlab not found` in PATH) — assessed run-authenticity from file timestamps + internal t-stat consistency instead.

---

## PASS items (doctrine + econometrics that hold up)

- **No commits/stages/pushes.** Working tree is dirty, but from other items. [stated/verified]
- **au_pac.mod is NOT touched by B9.** The working-tree `au_pac.mod` diff is entirely item
  A6-fiscal-literal-naming (`alpha_tauG_y`, `alpha_bG_y`, `rho_wealth_smooth` — fiscal/wealth-law
  literals). All B9 parameters are UNCHANGED: `rho_wtH=0.50` (:4194), `alpha_tr_u=0.30` (:1259),
  `eps_prop stderr=0.015` (:4343). No coefficient promotion occurred. [verified via git diff + grep]
- **Closed items untouched** (theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, b_HtM=0.32). B9 explicitly
  excludes `b_HtM`. [verified]
- **Units doctrine on u_gap is CORRECT — this is the one place a 100x seam could hide, and it doesn't.**
  `au_pac.mod:1129` states explicitly that `u_gap` is FRACTION-class (0.01 = 1pp). The estimator divides
  `l2.u_hat` (pp) by 100 to match, so `alpha_tr_u` and `alpha_wtH_u` are genuine fraction-on-fraction
  coefficients consistent with the model convention. `alpha_tr_u=3.61` is a real magnitude finding, NOT a
  units artifact. [verified]
- **SA-vs-Trend / date-parsing:** all series are SA (manifest confirms `absxlsx` SA sources); the direct
  xlsx read for `A2302931V` verifies the series ID at col 66 via `assert` and handles datetime/serial/
  day-first-string dates. No obvious SA/Trend trap. [verified — cannot execute, but code is defensively written]
- **Data present:** `abs_5206_household_income.xlsx`, `abs_5206_vol.csv`, `l2_data_layer_v2.mat` all exist.
  Manifest carries A2302915V/914T/924W/916W/939L/A2303940R; A2302931V correctly flagged as NOT in manifest.
- **LHS/RHS filtering is internally consistent:** l2 `u_hat` is a two-sided HP(1600) gap
  (`prepare_l2_data.m:200-203`); the estimator's `wt_gap`/`tr_gap` are also two-sided HP(1600). Same
  methodology on both sides — defensible for a reduced-form AR-gap regression. [verified]
- **No over-claimed verification.** The report makes NO bit-identity or BK/gate-pass claim (correct — B9 is
  estimation-only, no model rebuild). Timestamps (results written 23 s after estimator) + sane t_OLS-vs-t_NW
  spreads support an actual run rather than fabricated numbers.

---

## Issues found (concrete, actionable)

### [MUST-FIX] Self-contradicting sign note in the delivered artifact
`results_household_income_block.txt:72` (and identically `estimator:348`) states:
> `tr_H: ... u_gap loading is STRUCTURAL (countercyclical benefits), should be negative-signed in FRACTION
> class (more unemployed -> more benefits).`

This is **internally wrong and contradicts everything else in the deliverable**:
- The model calibrates `alpha_tr_u = +0.30` (POSITIVE), comment "u_gap up -> transfer income up".
- The estimator's own estimate is `+3.61` (POSITIVE).
- The report body (line 143) correctly says "The positive sign is correct."
- "More unemployed -> more benefits" IS a positive u_gap->transfers relationship. The clause "should be
  negative-signed" is the opposite of what "more unemployed -> more benefits" implies.

Impact: this note lives in the `results.txt` artifact a human uses to adjudicate promotion of `alpha_tr_u:
0.30 -> 3.61`. A reviewer reading it could wrongly conclude the promoted value has the wrong sign, or that
the +3.61 estimate contradicts theory. The numbers are fine; the embedded interpretation is self-refuting.
FIX: delete "should be negative-signed in FRACTION class" — the correct statement is "positive-signed
(more unemployment -> more transfer income)."

### [MINOR over-claim] Non-existent "conflated comment" for alpha_wtH_u
Report line 140 asserts the model comment on `alpha_wtH_u` "conflated the wt_H and tr_H channels." There is
NO comment on `alpha_wtH_u` at `au_pac.mod:4196` — it is a bare assignment. The countercyclical comment
lives correctly on `alpha_tr_u` (:1259). The [inferred] claim attributes a calibration mistake that does
not exist in the code. The substantive point (a positive labour-income-on-unemployment loading is
economically odd) is fair, and the estimate is insignificant anyway, so this does not change any promotion
call — but the report should not assert a mislabelled comment that isn't there.

### [TRIVIAL] Stale line-counts
Report line 179-180 says estimator "382 lines" / results "81 lines"; actual 411 / 80. Cosmetic.

---

## Numeric spot-checks (all consistent)

- `rho_wtH`: 0.50 -> 0.766, t_NW=+13.98, stable across specs A/B/C (0.709/0.766/0.748). Promotion case is
  genuinely strong. [confirmed from results.txt]
- `alpha_tr_u`: 0.30 -> 3.61, t_NW=+2.92, stable across D/E/F (3.44/3.61/3.70), correctly signed POSITIVE.
  The "~12x" framing (0.30 vs 3.61) is arithmetically right. Interpretation (1pp u shock -> 3.6% transfer
  gap via u_gap_frac x alpha) is coherent given the fraction-class scaling.
- `eps_prop`: 0.015 -> 0.032, from prop AR(1) residual SD; stochastic-sim-only, correctly noted as
  non-IRF-moving.
- The insignificant tau/alpha_wtH_u/alpha_wtH_y items are honestly reported as do-not-promote.
- `eps_fw` honestly reported as not estimable (no ABS 5232 fin-asset stock) — a legitimate blocked sub-item,
  not papered over.

## Bottom line
The estimation is econometrically sound, units-correct, doctrine-compliant, and honestly scoped. It FAILS
only on a self-contradicting sign clause embedded in the `results.txt` artifact (the file a human reads to
adjudicate the `alpha_tr_u` promotion), which states the coefficient "should be negative-signed" when the
model, the data, and the report body all agree it is positive. One-line fix; numbers unaffected.
