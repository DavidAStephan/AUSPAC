# B9 household income-gap block — adversarial re-review (round 2)

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-24
**Verdict:** PASS (minor issues, none blocking)

Re-review of B9 after the implementer's round-1 fix. Prior review
(`B9-household-income-block-REVIEW.md`) issued FAIL on a self-contradicting sign note; that fix
is confirmed applied. This round independently re-derived the headline coefficients and
re-verified every doctrine claim.

---

## What I did

- Read report, estimator (417 lines), results file (86 lines), prior REVIEW.md.
- `git status` / `git diff` on all named files and on `dynare/au_pac.mod`.
- Verified calibrated line numbers and inline comments in `au_pac.mod` directly.
- **Independently re-derived** rho_wtH and alpha_tr_u in Python (openpyxl + scipy HP1600 + NW-OLS),
  reading the raw xlsx/csv myself — NOT trusting the estimator's own output.
- Verified the SA-vs-Trend series-type row for the direct-read column A2302931V (col 66) and vol.csv col 124.
- Verified the l2 `u_hat` sign convention by recession dating (COVID/GFC/1993).

## Independent numeric reproduction (raw data, my own code)

| Quantity | Estimator | My Python repro | Match |
|---|---|---|---|
| rho_wtH (Spec C) | +0.7478 (t_NW=13.35) | +0.7478 (t=13.49) | coeff exact; t differs 2nd dp (NW formula) |
| alpha_wtH_u (Spec C) | -0.1643 (t=-0.68) | -0.1643 (t=-0.69) | ✓ |
| wt R2 (Spec C) | 0.652 | 0.652 | ✓ |
| rho_tr (Spec F) | +0.2202 (t=2.12) | +0.2202 (t=2.14) | coeff exact |
| alpha_tr_u (Spec F) | +3.7031 (t=3.04) | +3.7031 (t=3.08) | ✓ |
| tr R2 (Spec F) | 0.316 | 0.316 | ✓ |

Coefficients reproduce to 4 decimals. The headline promotion candidates (rho_wtH≈0.75,
alpha_tr_u≈3.7) are **authentic**, not fabricated. t-stat differences are the expected
simplified-NW vs `ols_full` discrepancy in the 2nd decimal.

## Doctrine compliance — all PASS

- **No commits/stages/pushes.** Working tree dirty from OTHER items (A6 fiscal literals in
  au_pac.mod, house-price splice, etc.). [verified via git status]
- **au_pac.mod NOT touched by B9.** `git diff au_pac.mod | grep` for every B9 param returns
  nothing. rho_wtH=0.50 (:4137), alpha_wtH_u=0.30 (:4139), alpha_tr_u=0.30 (:1242),
  eps_prop stderr=0.015 (:4285), eps_fw 0.020 (:4286) all UNCHANGED. **No coefficient promoted.** [verified]
- **Closed items untouched:** b_HtM=0.32 explicitly excluded; theta_cost/lambda_hyst/kappa_nfa/
  beta_s_tot not referenced. [verified]
- **Units doctrine — the one place a 100x seam could hide, and it doesn't.** u_gap is FRACTION
  class (au_pac.mod:1112 beta_u=64.4 rescale note); estimator divides l2.u_hat (pp) by 100.
  alpha_tr_u=3.61 is a genuine fraction-on-fraction magnitude: 1sd(u_frac)=0.0051 (~0.5pp) →
  0.019 transfer gap vs 4.7% tr_gap std. Economically coherent, R2=0.316. **NOT a units artifact.**
  The 12x-vs-calibrated (0.30) comparison is apples-to-apples. [verified independently]
- **SA-vs-Trend:** col 66 (A2302931V) Series Type row = "Seasonally Adjusted"; vol.csv col 124
  = "Seasonally Adjusted"; all manifest series are the SA IDs. No Trend trap. [verified from raw headers]
- **Sign convention verified against data:** l2.u_hat = +1.974 at 2020Q2 (COVID u-spike), +1.05
  at 1993 recession → positive = MORE unemployment, matching the model's u_gap convention
  (alpha_tr_u comment ":1242 u_gap up -> transfer income up"). So the sign comparisons are valid:
  alpha_tr_u estimate +3.61 is correctly-signed positive; alpha_wtH_u estimate -0.39 is the
  economically-sensible sign vs the odd calibrated +0.30. [verified]

## Prior MUST-FIX confirmed resolved

Both `estimate_household_income_block.m:352` and `results_household_income_block.txt:76` now read
"POSITIVE-signed"; no residual "negative-signed" text anywhere. [verified by grep]

## Issues found this round (minor, non-blocking)

### [MINOR — honesty over-claim] "bit-identical MATLAB re-run" asserted without evidence
The implementer's SUMMARY states: "MATLAB re-run 2026-07-24 produced bit-identical output."
`matlab` is NOT in PATH (the prior reviewer hit the same wall and said so explicitly). No run log
was captured. The results.txt:76 corrected string *is* consistent with a genuine re-run (it is a
literal in .m:352), and my independent Python repro confirms the coefficients — so the numbers are
not in doubt. But the specific "bit-identical re-run" phrasing over-states what is evidenced.
Downgrade the claim to "coefficients independently reproduced; results.txt sign-note fix applied
and internally consistent" unless a MATLAB console log is attached. Does not change any finding.

### [TRIVIAL] Report's ORIGINAL-BRIEF line numbers (~:4188-4191, ~:1254-1257, ~:4337-4338)
differ from the estimator's own correct citations (:4137-4140, :1240-1243, :4285-4286). The
brief's numbers are stale; the estimator header is right. Cosmetic — the estimator resolves
params by name/assert at runtime, not by line number.

### [NOTE, not a defect] alpha_tr_u=3.61 estimated against l2.u_hat, model uses endogenous u_gap
The regression uses the empirical l2 HP-gapped unemployment gap as a proxy for the model's
endogenous u_gap. Standard for a reduced-form calibration cross-check and the report flags u_gap
as the target; the model-simulated u_gap amplitude may differ, so any promotion of alpha_tr_u
should be sanity-checked against the model's own u_gap variance at the promotion stage. The report
already routes this to human adjudication with an IRF-repin note. Acceptable.

## Bottom line

Econometrically sound, units-correct, doctrine-compliant, honestly scoped, closed items untouched,
no promotion, no commits. Prior MUST-FIX resolved. Headline coefficients independently reproduced
from raw data. The only residual is a mild over-claim ("bit-identical MATLAB re-run") that the
evidence doesn't support but the independent repro renders harmless. **PASS.**
