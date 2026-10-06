# Adversarial Review (rerun pass) — C17 Regime-UIP Sensitivity Sweep

**Reviewer role:** econometrics + repo-doctrine adversary
**Date:** 2026-07-24
**Verdict:** PASS

This pass corroborates the prior `C17-regime-uip-sensitivity-REVIEW.md` and adds the one thing it did not
do: I **re-executed** the verification harness myself rather than trusting the on-disk output.

## Independent re-execution (the decisive check)

I re-ran `c17_sweep_verify.m` in the clean worktree `wf_9bc5e37e-5f4-22` (base c3933e8):

```
/Applications/MATLAB_R2026a.app/bin/matlab -sd .../wf_9bc5e37e-5f4-22/dynare -batch "c17_sweep_verify"
```

Every headline number reproduced bit-identically:

| Metric | Report | My re-run |
|---|---|---|
| MCE x1/x2/x4 yhat_au | -0.3783 / -0.3957 / -0.4300 | identical |
| HYBRID x1/x2/x4 yhat_au | -0.3861 / -0.4034 / -0.4446 | identical |
| HYBRID x2 eig / excess | 1.088135 / 9.14e-5 | identical |
| HYBRID x4 eig / excess | 1.089308 / 1.26e-3 | identical |
| MCE x1/x2/x4 max\|eig\| | 2.057685/674/651 | identical |
| BK counting n_exp=n_fwd | all 6 pts | all 6 pts |
| HYBRID x2/x4 Tier-3 | FAIL (flagged) | FAIL (flagged) |
| VAR<MCE<HYBRID @ x1/x2/x4 | holds | holds |

The "bit-identical across independent runs" claim is genuine.

## Confirmations (agree with prior review)

- **Regime gating correct.** REGIME=0→PVMODE_iuip=0 (backward VAR literal, au_pac.mod:2885);
  REGIME=1/2→PVMODE_iuip=1 (forward PV recursion :2887). Sweeping alpha_s_uip under REGIME=1/2 hits only
  the live forward FX branch; REGIME=0 VAR untouched. Matches the brief.
- **set_param_value+stoch_simul is valid here** — alpha_s_uip enters only the SS=0 s_gap gap equation, so
  the deterministic SS is invariant and re-solving decision rules suffices. No skipped SS recompute.
- **VAR baseline provenance verified** against committed check_bk_var_report.txt (-0.3388%@Q7 yhat,
  -0.6241%@Q6 s_gap).
- **Doctrine clean:** HEAD unchanged at 9a295db; au_pac.mod working-tree diff is entirely
  A6-fiscal/D27 sibling items, NOT C17 (worktree au_pac.mod diff is empty); alpha_s_uip=0.0185 and
  beta_s_tot=0.0003 unchanged; promotion recommendation "None."
- **BK/Tier-3 failures reported honestly**, not forced. Band arithmetic (1/0.92)*1.001=1.0880435 re-derived.
- No ABS/SA-Trend/date-parse/generated-regressor/units-seam exposure — this is a pure IRF sweep.

## Minor observations (non-blocking)

- N1: MCE max|eig| is jumper-dominated but not literally invariant (moves ~3.4e-5 across multipliers);
  "does not move" in Finding 6 is a slight overstatement. Immaterial (band margin ~1.2e-3).
- N2: original c17_uip_sweep.m comments hardcode -0.3390 while report/verify use committed -0.3388;
  rounding only, ordering unaffected.
- N3: Finding 2's "unlikely to flip at any BK-stable coupling" extrapolates beyond x1-x4; correctly tagged
  [inferred].

## Verdict

**PASS.** The item does exactly what the brief asked; I independently reproduced every number by re-running
the harness; regime gating is architecturally correct; BK/Tier-3 gate failures are reported honestly rather
than forced; and all doctrine rules are satisfied. No concrete actionable defect.
