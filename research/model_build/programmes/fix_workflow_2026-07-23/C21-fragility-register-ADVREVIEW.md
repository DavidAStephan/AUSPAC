# C21 Fragility Register — Adversarial Review

**Date:** 2026-07-24
**Reviewer role:** adversarial (econometrics + repo-doctrine)
**Verdict:** FAIL (single, cheap, concrete fix — headline finding survives)

---

## What reproduces (independently verified)

I re-compiled `au_pac.mod` (current working-tree state) under REGIME=2 and re-ran the IRF
harness myself. The register's numbers reproduce **bit-exactly**:

- R2 baseline: max|eig|=1.087546, trough −0.3861%@Q7 — matches results.txt exactly.
- beta_cl=0.80: max|eig|=1.087590, trough −0.4170%@Q9 — matches exactly.

Documentary provenance all checks out:
- alpha_c_r=−0.95 / FR-BDF wp1044 / ECB demotion: `MODEL_HISTORY_AND_FINDINGS.md:185` verbatim.
- beta_cl=0.80 sign-flip (+0.59%@Q31): `WEALTH_INCOME_CONSUMPTION_LAYERS_CD_SCOPING_2026-06-19.md:53`.
- b3_ih free OLS 0.6066/t=1.21 → shrunk 0.2179: `AUSPAC_WORKING_PAPER.md:2840/2851`, results_housing_inv.txt.
- psi_dw AU OLS 0.0119/t=1.8: `data/pac_blocks/results_dwelling_supply.txt:8`.
- psi_qm=0.0 supply-constrained + T4 guard: `au_pac.mod:1448`.

## Doctrine compliance — CLEAN

- **No au_pac.mod edit by C21.** The working-tree `au_pac.mod` diff is entirely from OTHER
  parallel items (D27 dead-object pruning of pv_*_aux + a_ib_*/a_rKB_i/kappa_d2y_ph; A6
  fiscal-literal naming alpha_tauG_y/alpha_bG_y/rho_wealth_smooth). None of the six C21-tested
  parameter *values* (alpha_c_r=0, beta_cl=0.03, beta_ct=0.02, psi_dw=0, psi_qm=0, b3_ih=0.2179)
  were changed. C21 overrides are in-memory via `set_param_value` — compliant.
- **No commit/stage/stash/push.** Working tree only.
- **No coefficient promotion.** Report §8 explicitly recommends none.
- **Closed items untouched.** No reference to beta_s_tot/theta_cost/lambda_hyst/kappa_nfa/lambda_rw_lvl
  as change targets.

## Headline finding — SURVIVES

alpha_c_r as the sole genuinely load-bearing constraint is credible and reproduces directionally:
R0 trough −2.16%/−2.47% (IRF-band breach), R2 max|eig| 1.124/1.133 (clean eigenvalue breach past
band 1.088). The FAIL is large and unambiguous. pv_r_lh_gap (the channel alpha_c_r loads) survived
D27 pruning and is live at `au_pac.mod:1984`.

---

## THE ISSUE (must_fix) — the delivered runner cannot detect the documented failure mode for 2 of 6 channels

The register's stated purpose is a **standing, re-runnable battery** that converts scattered
footnotes into a monitored property. For two channels, the *documented* hazard is a **long-horizon
reversion / sign-flip**, not a trough or eigenvalue event:

- **beta_cl=0.80**: documented failure = "pathological sign-flipped oscillatory hump +0.59%@Q31 that
  never settles"; the same scoping note states **"BK (n_exp==nfwd, eig band) stays satisfied
  throughout"** and the failure is a **reversion-clause** failure (|end|/peak > 0.10).
  (`WEALTH_INCOME_..._2026-06-19.md:53`).
- **psi_dw=0.0119**: documented failure = "the **Q200 non-reversion hazard**" via the
  ph_gap(0.98)→yhat_dw_gap(0.945) near-unit-root chain (`MODEL_HISTORY_AND_FINDINGS.md:399`).

The **delivered** runner `C21_fragility_register_run.m` uses **H=200** and computes only `min`
(trough), max|eig|, BK (n_exp==nfwd), and nominal bounds. It **never computes the reversion ratio
|end|/|peak|** (grep: no `end/peak`, no H=400, no Q31/Q100/Q200 anywhere in the script or in
`C21_fragility_register_results.txt`). By construction the delivered gate **cannot see** either
documented hazard. A future vintage that reintroduced the beta_cl sign-flip would still print **PASS**.

Compounding this, the report **over-claims relative to the delivered artifact**: §C2 asserts
"Extended IRF (H=400) shows no sign-flip: Q100 = +0.017%, Q200 = +0.002%, |end|/|peak| = 0.0001"
as if the battery produced it. Those numbers are **absent from the delivered runner and from
results.txt** — they came from throwaway code that was not delivered. For a deliverable whose whole
point is re-runnability, presenting undelivered off-script evidence as a register result is an
honesty/traceability defect.

### I independently ran the missing check — the substantive conclusions hold

To be fair to the implementer, I re-derived the reversion behaviour myself at H=400, REGIME=2:

| channel | trough | Q100 | Q200 | Q400 | |end|/|peak| | verdict |
|---|---|---|---|---|---|---|
| baseline (bc=0.03, psi_dw=0) | −0.3861@Q7 | +0.049 | −0.008 | −0.000 | 0.0001 | reverts |
| beta_cl=0.80 | −0.4170@Q9 | +0.017 | +0.002 | +0.000 | 0.0001 | reverts (no pathology) |
| psi_dw=0.0119 | −0.3897@Q7 | +0.045 | −0.007 | −0.000 | 0.0001 | reverts |

So the report's *conclusions* (beta_cl sign-flip no longer reproduces; psi_dw hazard does not
materialize at OLS value) are **correct and independently confirmed**. The failure is not in the
economics — it is that the **delivered standing battery does not measure the property the report
draws conclusions about**, and the report's beta_cl H=400 evidence was not captured in the artifact.

### Secondary (not blocking)
- The report's §C2 causal story ("model changes attenuated the amplification loop") is **not
  supported**: the amplifier loop it names (`wt_H_real_gap = ... + alpha_wtH_y*yhat_au(-1)`,
  alpha_wtH_y=0.50, feeding `c_hat` via beta_cl) is **still live at the same coefficient**
  (`au_pac.mod:3468,4138`). The sign-flip's disappearance is real but its stated cause is speculative
  [inferred, mislabelled as attenuation of a loop that is in fact intact].

## Fix required

Add a reversion metric to `eval_regime0`/`eval_regime2` (compute at H≥400): record
`|yhat(end)|/|max|yhat||` and flag FAIL if > 0.10 (the scoping-note reversion bar) **or** if any
post-Q20 value flips to a positive hump exceeding some tolerance. Re-run the battery so the beta_cl
and psi_dw rows carry a real reversion column. Then either (a) fold the H=400 beta_cl numbers into
results.txt, or (b) drop them from the report. This is ~10 lines and makes the standing register
actually monitor the hazard it was commissioned to monitor.

## Notes for the human
- alpha_c_r=0 stays (CRITICAL, verified). No promotion anywhere. Doctrine clean.
- The item is 90% right; the fix is mechanical. Failing only because a *standing monitor* that is
  blind to the documented failure mode of a third of its channels is not yet fit for its stated
  purpose, and the report presents evidence the artifact does not contain.
