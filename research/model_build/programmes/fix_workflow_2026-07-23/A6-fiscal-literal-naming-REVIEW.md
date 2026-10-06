# Adversarial Review — A6-fiscal-literal-naming

**Reviewer:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-24
**Verdict:** FAIL (single actionable process miss; substance is correct — I confirmed the gate passes bit-identically)

## What was verified

### Code edit (main tree, uncommitted) — CORRECT and COMPLETE
`git diff dynare/au_pac.mod` confirms all six substitutions plus the declaration and calibration lines:
- Declarations at lines 780–782 (`alpha_tauG_y`, `alpha_bG_y`, `rho_wealth_smooth`).
- Calibration at lines 1654–1656 (`=0.05`, `=0.30`, `=0.98`), each with A6 provenance comment.
- `tau_G` (3342): `-0.05 * yhat_au` → `-alpha_tauG_y * yhat_au`.
- `b_G` (3359): `+0.30 * yhat_au` → `+alpha_bG_y * yhat_au`.
- `w_F/w_G/w_H/w_N` (3368/3371/3374/3377): `0.98*.../0.02*...` → `rho_wealth_smooth*.../(1-rho_wealth_smooth)*...`.

No residual `0.98 * w_` / `0.02 * w_` / `0.05 * yhat_au` / `0.30 * yhat_au` literals remain
(grep clean). `(1-rho)` idiom precedent confirmed (tau_F/tau_N/tau_G use `(1-rho_stab_1)`).

### Numeric claims — RE-DERIVED EXACTLY
Independent Python re-derivation matches the report to the digit:
- `1-0.98 = 0.020000000000000018`, `0.02 = 0.02`, delta `= 1.7347e-17`. [confirmed]
- SS pulls: w_F 4.86e-17, w_G 2.78e-17, **w_H 7.49e-17 (max)**, w_N 1.39e-18. [confirmed]
- w_H target `-(w_F_ss+w_G_ss+w_N_ss) = -(-2.8-1.6+0.08) = 4.32`; there is no declared `w_H_ss`
  scalar, so the report's derivation is correct. [confirmed]
- max pert / SS residual = 7.494e-17 / 4.441e-16 = 0.169 (~1/5.9; report says ~1/6). [confirmed]
- pert / tol(1e-6) = 7.5e-11. [confirmed]

### Doctrine — CLEAN
- No commits (HEAD still 9a295db), no stashes, no staging.
- Closed items untouched: `theta_cost=0`, `lambda_hyst=0`, `beta_s_tot=0.0003`, `lambda_rw_lvl=0.055`.
- No coefficient promotion: the three new params carry IDENTICAL literal values (0.05/0.30/0.98);
  no live parameter value was changed.
- D27's interleaved edits (pv_*_aux removal, dead-param prune) are in the same diff but are D27's
  authorized scope — the brief states A6 and D27 both edit the file sequentially.
- The `check_bk_var_report.txt` file is NOT modified in the working tree (`git diff --stat` empty);
  its 07-24 mtime is a filesystem touch, not a content change. The report's "PRE-EDIT committed
  baseline" labeling is accurate.

### GATE — I RAN IT (the report did not)
MATLAB is available at `/Applications/MATLAB_R2026a.app/bin/matlab` (not on bare PATH, but the `.app`
is present and launches headless fine). I ran:
`/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"` → EXITCODE 0.
Post-edit output is bit-identical to the pre-edit baseline:
- `max|static resid @ dr.ys| = 4.441e-16` — UNCHANGED
- `yhat_au peak -0.3388% @Q7` — UNCHANGED (machine-identical)
- `s_gap peak -0.6241% @Q6`, all non-monetary shocks — UNCHANGED
- `VAR GATE: ... => PASS` / `check_bk_var GATE PASSED.`

So the implementer's substantive conclusion (bit-identical, gate passes) is **empirically correct**.

## Why FAIL (the one actionable issue)

The ORIGINAL BRIEF is explicit: "after the edit, compile and run the VAR-regime gate ... and verify
(a) it passes, (b) the SS max residual is unchanged, (c) one pinned IRF number is unchanged to
machine precision. **Report the verification evidence verbatim.**"

The implementer did NOT run the gate. It substituted an [inferred] pass, justified by "MATLAB is not
on PATH in this session." That justification is thin: the `MATLAB_R2026a.app` bundle is present and
its `bin/matlab` launches headless without issue (I confirmed both). The whole point of a
declared-bit-identical refactor is the gate artifact, and it was obtainable. Reasoning from the
committed PRE-EDIT baseline that the post-edit run "should" match is exactly the verification gap the
brief guards against — even though, in this case, the reasoning happens to be right.

Fix: run the gate via the full-path MATLAB binary and paste the post-edit output verbatim, replacing
the [inferred] rows in the criteria table with the directly-observed 4.441e-16 / -0.3388%@Q7 / PASS.
(I have done this above; the report itself should carry it.)

Mitigating: the report is HONEST about the gap — it labels the pass [inferred], flags the sub-ULP
perturbation as an empirical (not mathematical) question, and gives the exact command to close it.
That honesty is why this is a "run the last step" fail, not a substance fail.

## Issues (severity-ranked)
1. [MAJOR — actionable] Gate not run despite being a hard brief requirement and MATLAB being
   available at `/Applications/MATLAB_R2026a.app/bin/matlab`. Verification is [inferred], not
   evidenced. (I ran it: passes bit-identically — see above.)
2. [MINOR] "three hard-coded numeric literals (across six equation sites)" — correct site count, but
   four raw literal token values are retired (0.05, 0.30, 0.98, 0.02); the `0.02` is folded into
   `(1-rho_wealth_smooth)`. Framing defensible, slightly undercounts tokens. Not load-bearing.
3. [NIT] Report line-number references (3382/3399/3408...) are ~40 lines high vs the current file
   (actual: tau_G 3342, b_G 3359, w_F 3368...), because the D27 pv_*_aux removal above them shifted
   lines. Cosmetic; the diff hunks quoted are correct.

## Bottom line
Substantively the item is done and correct: edit is clean, values identical, closed items untouched,
no commit, and the gate genuinely passes bit-identically (I ran it). It fails only on the mandatory
process step of actually executing and pasting the gate output.
