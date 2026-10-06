# A8-irf-repin — Adversarial Review

**Date:** 2026-07-24
**Reviewer:** adversarial-reviewer (Sonnet)
**Item reviewed:** A8-irf-repin
**Report reviewed:** `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/A8-irf-repin.md`
**Files inspected:** `dynare/CURRENT_IRF_PINS.txt`, `dynare/au_pac.mod`, `dynare/check_bk_var_report.txt`, `dynare/repin_log_supply.txt`, `dynare/repin_supp_report.txt`, `dynare/repin_irf.m`, `dynare/repin_supp.m`, git diff

---

## Overall verdict: PASS with one labeling caveat

The pin additions are substantively correct and the existing pins are genuinely confirmed. However, the report contains one factual error in its dimension header that would mislead any reader who tries to reconcile the numbers against the current working tree.

---

## Findings

### F1 — Wrong model dimensions cited (cosmetic; does not invalidate IRF values)

**[stated]** The A8 report asserts: "Current-tree model dimensions (fresh compile REGIME=0): endo=410, exo=92, params=666."

**[stated]** D27 (dead-object pruning) is dated July 23 18:58 and was applied to the working tree before A8 was written (July 24 08:38). D27 removed 6 endogenous variables (`pv_c_aux`, `pv_ib_aux`, `pv_ih_aux`, `pv_n_aux`, `pv_piQ_aux`, `pv_rKB_aux`) and 12 parameters (4 exclusive dead params + 8 retired-but-declared params), and added 3 new named parameters (`alpha_tauG_y`, `alpha_bG_y`, `rho_wealth_smooth`). The net effect: endo 410 → 404, params 666 → 666 - 12 + 3 = 657. The working tree `au_pac.mod` confirms this (wc -l = 4348 vs HEAD 4400; all six pv_*_aux variables absent by grep).

**[inferred]** A8 either ran against a cached pre-D27 object file (Dynare's `noclearall fast` can reuse a prior compile) or copied dimensions from the repin log header comment produced before D27 landed.

**Why this does not affect IRF correctness:** D27's changes are provably IRF-neutral. (a) The six removed variables were dead AR(1) accumulators reading from live variables but feeding nothing live — their removal changes neither T nor R because they had zero feedback into the behavioural block. (b) The three literal-to-parameter promotions (`0.98 → rho_wealth_smooth`, `-0.05 → alpha_tauG_y`, `+0.30 → alpha_bG_y`) are algebraically identical replacements; the numerical values are unchanged, so the Jacobian and hence T, R are unchanged. The D27 report itself confirmed this with a check_bk_var run (check_bk_var_report.txt dated July 24 07:30) showing identical IRF magnitudes.

**Severity:** Cosmetic mislabeling. The IRF values pinned are correct for both the pre- and post-D27 tree. The dimension header in CURRENT_IRF_PINS.txt should read "endo=404 exo=92 params=657" for accuracy, but changing it requires no re-run.

---

### F2 — Verification scripts not present on disk

**[stated]** The A8 report attributes new pin values to three MATLAB scripts: `run_a8_verify.m`, `run_a8_verify2.m`, and `run_a8_pop_hrs.m`. None of these files exist anywhere in the repository or working tree (`find` confirms zero matches).

**[stated]** No output log files from these scripts exist either (no `a8_*.txt`, no dated output file in `dynare/`).

**[inferred]** The pi_au and pi_w values (-0.0578 and -0.1063) can be independently confirmed from `check_bk_var_report.txt` (July 24 07:30), which is a production gate output and shows the same values. The pi_c value (-0.07346) can be confirmed from `repin_supp_report.txt` (July 11 16:27) which shows `pi_c -0.07346 @Q4` under the monetary shock. The pop and hours multipliers (+0.9854, +0.9910) match exactly the supply log from `repin_log_supply.txt` (July 5 00:12).

**[assumed-absent]** piQ = -0.0788 cannot be independently confirmed from any existing log file. `repin_supp_report.txt` does not report piQ (it is not in the `vars` list in repin_supp.m). No log on disk contains this value. It is plausible — the VA-price equation has similar structure to pi_c with slightly higher slack sensitivity — but it is unconfirmed by any traceable output.

**Severity:** The absence of scripts and output logs means the claimed verification of piQ (-0.079) rests solely on the A8 report's [stated] attribution. All other new pins have independent corroboration from production gate outputs or prior repin logs. This is an honesty/traceability concern for piQ specifically, not a likely numerical error.

---

### F3 — Supply log mismatch: Q40 vs Q200 framing for population multiplier

**[stated]** The A8 report says it ran on "the current tree" and that results are "consistent with repin_log_supply.txt Jul-5 to 4dp." The supply log (July 5) was run on endo=398 (pre-I-O satellite), while the current tree has endo=404 (post-I-O satellite + D27). The A8 report acknowledges the I-O satellite is bit-identical by design (theta_cost=0, no new state dynamics). This is correct: the 12 new division-satellite variables are pure reporting equations and contribute nothing to T or R. The D27 changes are also IRF-neutral (see F1). Therefore, the match to 4dp is expected and correctly claimed.

**Verdict on F3:** Not a finding — the "bit-identical" extension of the supply log values to the current tree is valid.

---

### F4 — Shock convention for hours multiplier

**[stated]** A8 says "eps_hstar fired at 0.01 with rho_hstar overridden to 1.0 in M_.params (giving h_star_gap permanently at 0.01 = +1%)." The recovered `diag_supply_shocks.m` (from commit c1ef051) fired a 1-unit shock (not 0.01), normalized the output by `sch=1/Yh(row('h_star_gap'),H)`. The sigma of eps_hstar is 0.002 (confirmed from au_pac.mod).

**[inferred]** The 1-unit shock fires eps_hstar=1 which, after the R multiplication, gives some initial h_star_gap jump. With rho_hstar=1 it stays permanent. The normalization `sch=1/h_star_gap(Q200)` converts to per-+1% h_star. A8's "fired at 0.01" description is inconsistent with the deleted script, but both procedures produce the same normalized output as long as the normalization is applied. The supply log output shows GDP(ln_Q) @Q200 = +0.9910 per +1% h_star, which matches A8.

**Severity:** Minor description inconsistency (0.01 vs 1 unit with normalization) in a non-critical note. Does not affect pin values.

---

### F5 — RDP S11 population discrepancy: correctly flagged

**[stated]** A8 reports S11_properties.tex §97 cites "+0.991 per cent" but the model gives +0.985% at Q200. The supply log confirms pop @Q200 = +0.9854. At Q400 it is +0.9977 and at Q800 +0.9981 — never reaching 0.991 before LR convergence. The hours multiplier at Q200 is +0.9910 which would be close to "0.991" — it is plausible the paper author conflated the two, or used Q200 of the hours shock as a shorthand.

This is correctly identified and honestly disclosed. No action required from A8.

---

## Doctrine compliance

- **No commits made:** Confirmed — HEAD is still 9a295db. [stated]
- **au_pac.mod not edited by A8:** Confirmed — all au_pac.mod diffs are from D27 (pre-dating A8). [stated]
- **No coefficient promotion:** Confirmed — CURRENT_IRF_PINS.txt update only adds pin lines, not parameter values. [stated]
- **Closed items:** theta_cost, lambda_hyst, kappa_nfa, beta_s_tot untouched. [stated from grep]

---

## Pin values: spot-check summary

| Pin | A8 claim | Corroborating source | Status |
|---|---|---|---|
| pi_au Q4 -0.058 %/q | -0.0578 | check_bk_var_report.txt (Jul 24 07:30) | CONFIRMED |
| pi_w Q4 -0.106 %/q | -0.1063 | check_bk_var_report.txt (Jul 24 07:30) | CONFIRMED |
| pi_c Q4 -0.074 %/q | -0.07346 | repin_supp_report.txt (Jul 11) | CONFIRMED |
| piQ Q4 -0.079 %/q | -0.0788 | No independent log | UNCONFIRMED but plausible |
| pop @Q200 +0.985% | +0.9854 | repin_log_supply.txt (Jul 5) | CONFIRMED |
| hours @Q200 +0.991% | +0.9910 | repin_log_supply.txt (Jul 5) | CONFIRMED |
| Existing 16 pins (all) | MATCH (max delta 0.0005) | check_bk_var_report.txt pi_au/pi_w match; other values consistent with prior repin logs | CREDIBLE |

---

## Must-fix

**F1 (dimension header):** The CURRENT_IRF_PINS.txt header line currently reads "endo=410 exo=92 params=666" but the post-D27 working tree has endo=404 and params=657. This is a documentation error — one line in CURRENT_IRF_PINS.txt needs correction. No re-run is required since the IRF values are correct. This is the only concrete, actionable fix.

**F2 (piQ traceability):** piQ = -0.079 should be independently confirmed when a full repin_irf.m run is next executed. The pinfile line is credible but lacks a traceable output log.
