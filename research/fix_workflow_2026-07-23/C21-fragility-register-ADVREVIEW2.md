# C21 Fragility Register — Adversarial Review (Round 2, of the repair)

**Date:** 2026-07-24
**Reviewer role:** adversarial (econometrics + repo-doctrine)
**Verdict:** FAIL (one concrete, actionable specification/attribution defect; the numerics and headline finding survive)

---

## Scope

This is the second-round review, of the **repair** the implementer made in response to round-1
(`C21-fragility-register-ADVREVIEW.md`). Round-1 raised three issues (H=200→400 + reversion metric;
off-script H=400 evidence; speculative causal story). I verified the repair addressed 1 and 2, and
found that the fix to issue 3 introduced/exposed a substantive specification-attribution defect.

## What the repair fixed (verified)

- **Issue 1 (H=200, no reversion metric) — RESOLVED.** `C21_fragility_register_run.m` now sets `H=400`
  (line 60) and both `eval_regime0` and `eval_regime2` compute `end_over_peak` (`|yhat(end)|/max|yhat|`)
  and `max_pos_after20` (`max(yhat[21:end],0)`), and the gate uses
  `revert_ok = (eop <= 0.10) && (maxpos < 0.25)` in both regimes (lines 134, 187). Wired correctly.
- **Issue 2 (off-script evidence) — RESOLVED.** The beta_cl H=400 numbers now appear in
  `C21_fragility_register_results.txt` (line 44: R2 beta_cl=0.80, `max_pos_after20 = +0.2398%`,
  `|end|/|peak| = 0.0001`). The report cites results.txt line references, not throwaway code.

## Numerics reproduce and are internally consistent (verified)

- `eig_band2 = max(1/disc)*(1+1e-3)` with disc `[beta_uip=0.92, kappa_10=0.97, beta_c=0.95, beta_w=0.98]`
  → **1.088043**, reproducing the results.txt value exactly (binding = 1/beta_uip). Confirms the R2 gate
  band was computed from live params, not hard-coded.
- SS residual `4.441e-16` both regimes; R0 baseline trough −0.3388%@Q7 / R2 −0.3861%@Q7; R2 baseline
  max|eig|=1.087546. All self-consistent. Round-1 already reproduced R2 baseline and beta_cl=0.80
  IRF numbers bit-exactly, so I did not re-burn a full recompile.
- Documentary provenance verbatim: `research/MODEL_HISTORY_AND_FINDINGS.md:185` (alpha_c_r=−0.95, FR-BDF
  wp1044, ECB demotion), `:399` (psi_dw Q200 non-reversion hazard),
  `WEALTH_INCOME_..._2026-06-19.md:53` (beta_cl=0.80 +0.59%@Q31 sign-flip). All check out.
- au_pac.mod line refs correct: c_hat beta_cl load at :2000; loop `wt_H_real_gap` eq at :3468;
  `alpha_wtH_y=0.50` at :4138; `pv_r_lh_gap` live at :1984 (survived D27 pruning).

## Doctrine compliance — CLEAN

- **No au_pac.mod edit by C21.** The working-tree `au_pac.mod` diff (96 lines) is entirely from OTHER
  parallel items (D27 dead-object pruning of `pv_*_aux`/`a_ib_*`/`a_rKB_i`/`kappa_d2y_ph`/retired
  `beta_s_perm`,`beta_px`,`alpha_pcom`; A6 fiscal literals `alpha_tauG_y`/`alpha_bG_y`/`rho_wealth_smooth`).
  None of the six C21-tested parameter *values* were changed in the tree; C21 overrides are in-memory
  via `set_param_value` and restored after each test.
- No commit/stage/stash/push. No coefficient promotion (§9 recommends none). Closed items untouched
  (beta_s_tot=0.0003 referenced as-live only, not changed; no theta_cost/lambda_hyst/kappa_nfa touch).
- alpha_c_r=0 headline finding SURVIVES: R0 trough −2.16%/−2.47% (band breach), R2 eig 1.124/1.133
  (clean past-band eigenvalue breach). Large, unambiguous, load-bearing. Correct.

---

## THE ISSUE (must_fix): the register monitors a DIFFERENT specification than the one whose hazard it claims to monitor

The register's stated purpose (report §8, §7.2, KEY NUMBERS) is that it *"will automatically flag any
future sign-flip via the max_pos_after20 gate"* and that the beta_cl sign-flip *"is a present-vintage
finding … the amplifying loop is still live at the same coefficient."* Both claims rest on the premise
that setting `beta_cl=0.80` in the current model reconstructs the specification that produced the
documented **+0.59%@Q31 sign-flip**. **It does not.**

**The documented sign-flip belonged to a rejected candidate loading form, not the shipping form.**
`WEALTH_INCOME_..._2026-06-19.md:53` (the report's own threshold-calibration source) states the +0.59%
hump arose from routing the labour leg as

  `beta_cl*(wt_H_real_gap(-1) − wealth_gap(-1))`   ← **netted against wealth_gap, into the LR target**

and the scoping note's NET VERDICT explicitly **rejects** the ECB labour-dominant weighting, recommending
the leg be **capped at ~0.10** and shipped as *wealth-anchor + small income legs*. The production model
(au_pac.mod:2000) ships the **additive** form

  `... + a_c_w*wealth_gap(-1) + beta_cl*wt_H_real_gap(-1) + ...`   ← **no netting; wealth enters separately**

I grep-confirmed there is **no `wt_H_real_gap − wealth_gap` netting anywhere** in au_pac.mod. So when the
runner sets `beta_cl=0.80`, it exercises the *additive* spec (which the results show tops out at
+0.240% in R2), **not** the *netted* spec whose +0.59% hazard is documented. No value of `beta_cl` in
the current model recreates the netted candidate.

**Consequences:**

1. **Mis-attributed causal story (report §5/C2, §7.2, marked [inferred]).** The report says the loop is
   *"still live at the same coefficient"* and attributes the sign-flip's disappearance to *"composite
   calibration changes elsewhere … altering the loop gain even though the structural coefficients of the
   loop itself are unchanged."* The simpler and correct explanation is that **the loading functional form
   differs** (netted-into-target vs. additive-in-c_hat). The report never mentions the netting. It should
   not present a speculative loop-gain story when a concrete spec difference explains the non-reproduction.

2. **Cross-spec threshold calibration.** `HUMP_THRESH=0.25%` is justified as *"2.3× baseline rebound and
   well below the scoping sign-flip +0.59%@Q31."* But +0.59% is the **netted-spec** hazard; the additive
   spec the runner actually tests peaks at +0.240% (R2) at beta_cl=0.80. The threshold's headroom claim
   compares two different specifications. The additive spec's own sign-flip magnitude (if any exists at
   large beta_cl) is undocumented and unquantified, so 0.25% is not demonstrably a meaningful boundary
   for the object being monitored — it happens to sit 0.010% above the observed additive-spec R2 value,
   which the report itself flags as MONITORED (~4% headroom). A gate whose threshold is anchored to a
   different equation form is not the standing property it is sold as.

3. **The "automatic flag" claim over-reaches.** A future vintage could re-introduce the *netted* labour
   leg (the exact thing the scoping note warned about) and the runner — which only ever perturbs the
   scalar `beta_cl` in the additive spec — would **not** exercise it, and could still print PASS. The
   register monitors a parameter magnitude, not the structural loading form that carries the hazard.

None of this touches the *conclusions* — beta_cl in the shipping additive spec at 0.80 genuinely does
not sign-flip (verified, +0.179%/+0.240%), and psi_dw at OLS genuinely reverts. The defect is that the
report **frames the register as monitoring the documented hazard when it monitors a different spec**, and
resolves round-1's issue-3 by substituting one speculative story ("loop attenuated") for the true,
checkable fact (different loading form) without stating it.

## Fix required (cheap, documentation-level)

In §5/C2 and §7.2 of the report, and in the runner's channel note for beta_cl:
- State explicitly that the +0.59%@Q31 hazard was measured under the **netted** candidate
  `beta_cl*(wt_H_real_gap − wealth_gap)` routed into the LR target, whereas the production/tested spec is
  **additive** `beta_cl*wt_H_real_gap` with wealth entering separately via `a_c_w`. This is the actual
  reason the sign-flip does not reproduce — replace the [inferred] "composite loop-gain attenuation"
  story with this [stated] fact.
- Re-derive or explicitly down-rank the 0.25% threshold's *"below scoping +0.59%"* justification, since
  that number is from a different spec. Either quantify the additive-spec sign-flip boundary (sweep
  beta_cl up until max_pos_after20 turns pathological in the additive form) or state that the threshold
  is a heuristic 2.3× baseline and drop the cross-spec comparison.
- Add one sentence noting the register perturbs the scalar `beta_cl` only and does **not** exercise the
  netted loading form; a future re-introduction of the netted leg would not be caught by this battery.

This is a report/comment edit plus (optionally) one added sweep row. No au_pac.mod change, no promotion.

## Secondary (not blocking)

- The report gives the alpha_wtH_y line ref inconsistently (`au_pac.mod:3468` in §5 body text vs `:4138`
  in Evidence Classification). Both are individually correct (3468 = equation, 4138 = assignment); tidy
  the body-text ref to the assignment line to avoid implying the coefficient is set at 3468.
- R2 alpha_c_r rows show `|end|/|peak|` = 0.0123/0.0127 (vs ~0.0001 elsewhere), consistent with a mildly
  non-reverting IRF under the eig>1 breach; harmless since those rows already FAIL on eig_ok, but worth a
  half-sentence so a reader doesn't think the reversion gate is what caught them.

## Notes for the human

- Numerics real and reproduce; doctrine clean; alpha_c_r=0 finding solid. The item is ~90% right.
- Failing only because the standing register's headline claim — that it monitors the documented beta_cl
  sign-flip — rests on treating an additive loading as the netted loading that actually carried the
  hazard, and the report resolves round-1's causal-story complaint with a speculative loop-gain
  explanation instead of the checkable spec-difference fact. The fix is documentation-level.

## Evidence classification

- [stated] Production loads `beta_cl*wt_H_real_gap(-1)` additively in c_hat, wealth via separate
  `a_c_w*wealth_gap(-1)`; no netting anywhere: au_pac.mod:2000 + grep (empty for `wt_H_real_gap`×`wealth`).
- [stated] Documented +0.59%@Q31 sign-flip was under netted `beta_cl*(wt_H_real_gap(-1)−wealth_gap(-1))`
  routed into the LR target; scoping NET VERDICT rejects ECB weighting, caps leg ~0.10:
  WEALTH_INCOME_..._2026-06-19.md:45–53.
- [stated] eig_band=1.088043 reproduces from live disc params (1/0.92·1.001). Numerics self-consistent.
- [stated] au_pac.mod diff is from D27/A6 parallel items, not C21; no C21 param value changed in-tree.
- [inferred] The additive spec's own large-beta_cl sign-flip boundary is unquantified; 0.25% threshold's
  "below +0.59%" justification is cross-spec and not demonstrably meaningful for the monitored object.
