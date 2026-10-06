# C18-irf-uncertainty-bands — Adversarial Review

**Reviewer role:** econometrics + repo-doctrine
**Date:** 2026-07-23
**Verdict:** FAIL (one concrete, actionable units-doctrine defect; otherwise sound and honest)

---

## What was checked and what holds up

Spot-checks that PASS:

- **SE provenance (PAC + wage):** All five OLS SEs are byte-exact against
  `data/pac_blocks/results_hac_tstats.txt`: b0_c=0.2006/SE0.0686, b0_ih=0.2974/SE0.0767,
  b0_n=0.5034/SE0.0365, b0_pQ=0.2577/SE0.0566, kappa_w(raw)=0.1793/SE0.2003 (t=0.90). [stated]
- **Mortgage SEs:** rho_lh=0.7996, t=20.65 → SE=0.0387 checks against
  `results_mortgage_anchor.txt`. omega_lh=0.8829=a2/(a2+a3)=0.1280/0.1450; a2 t=3.21 → SE(a2)≈0.040.
  The omega SE=0.072 is a plausible (if under-documented) delta-method figure. [inferred]
- **The pin:** `CURRENT_IRF_PINS.txt` carries `100bp eps_i: yhat_au peak -0.339% @Q7` for the
  production (REGIME=0) monetary IRF. Matches the pin-check target exactly. The script's own
  from-scratch baseline reproduces it: Q7=-0.3388%. [stated]
- **sigma_nm cascade:** The script sets gamma_ulc_nm=(1-0.35)*sigma_nm, gamma_uck_nm=0.35*sigma_nm.
  This exactly matches the mod: gamma_ulc_nm=0.3488=(1-0.35)*0.5366, gamma_uck_nm=0.1878=0.35*0.5366,
  alpha_nm=0.35. Correct. [stated]
- **GN remint for ih:** kappa_pac_ih reminted analytically per draw from drawn b0_ih — the
  growth-neutrality adding-up the brief asked for is respected on the housing block. [stated]
- **Doctrine (git/promotion/closed items):** No commits (HEAD still 9a295db). C18 outputs are
  untracked in `research/model_build/programmes/fix_workflow_2026-07-23/`. No script left in `dynare/`. No parameter
  promoted into au_pac.mod. The working-tree `dynare/au_pac.mod` diff is from a *different* item
  (A6-fiscal-literal-naming: alpha_tauG_y/alpha_bG_y/rho_wealth_smooth) and is unrelated to C18 —
  **not a C18 violation.** Closed items (theta_cost, lambda_hyst, etc.) untouched. [stated]
- **Honesty of shortcuts:** The report is commendably candid about the independent-normals
  shortcut, the excluded kappa_c_gn GN remint, the alpha_i [assumed] SE, and the b0_c
  bootstrap-vs-classical SE choice. These are honestly disclosed, not papered over.

---

## MUST-FIX — kappa_w injected ~191x too small: dropped x100 fraction→percent bridge (units seam)

This is a units-doctrine violation of exactly the kind the project context warns about
("cross-class couplings like beta_u=64.4, **kappa_w=351.7** are rescaled — do not 'fix' a
coefficient by eyeballing magnitude"). C18 did the forbidden move in reverse.

**What production carries** (`au_pac.mod:1171-1180`, [stated]):
```
kappa_w = 351.7;
// contemporaneous-gap slope 0.3432 %/q per pp (x100 fraction rescale = 34.32) ... APPLIED to the PV
// under pv_u_gap = lambda x u  (lambda=0.0976)  -> kappa_w = 34.32/0.0976 = 351.7
```
So the model-unit value is built by **two** steps: (i) x100 fraction→percent bridge
(0.3432→34.32), then (ii) /lambda_pv (34.32/0.0976=351.7).

**What the C18 script does** (`irf_uncertainty_bands.m:160-161`):
```matlab
kw_raw = max(0, 0.1793 + 0.2003*randn());
p(idx_kw) = kw_raw / lambda_pv;      % = 0.1793/0.0976 ≈ 1.837 at the mean
```
It applies **only** step (ii) and **drops the x100 bridge** in step (i). Result: every draw
injects kappa_w ≈ 1.84 (draw-mean), versus the production 351.7 — a factor of **~191x too small**.
(There is a secondary, smaller issue: the raw slope used is 0.1793 from results_hac, whereas the
production narrative is built from the ESAT-BVAR contemporaneous slope 0.3432; but the dominant
error is the missing x100.)

**Why this matters — it corrupts the fan's central claim, not just a tail:**
1. The wage→inflation→real-rate feedback loop is effectively switched OFF in **all 50 draws**,
   and the fan is *centred* on a kappa_w≈1.84 model while the pin/baseline uses 351.7. The Monte
   Carlo distribution is not centred on the production model.
2. The report's headline finding — "kappa_w_raw (t=0.90 insig) is the highest-uncertainty
   parameter but its monetary transmission channel is damped by rate smoothing" — is confounded.
   The channel looks damped in the fan largely because kappa_w was set ~191x too small in every
   draw, not (only) because of lambda_i smoothing. The claim that the bands are robust to
   wage-Phillips uncertainty is therefore **not evidenced**; the wage channel's true sensitivity
   was never explored.
3. The perturbation region is wrong. In correct model units the SD is ≈0.2003/0.0976*100 ≈ 205,
   so draws should span roughly kappa_w ∈ [~150, ~560], not [0, ~10]. The fan explored the wrong
   part of parameter space entirely for its single most-uncertain parameter.

**Fix:** apply the x100 bridge consistently: `p(idx_kw) = (kw_raw/lambda_pv) * 100` (and draw the
SE in the same units), OR — cleaner and less error-prone — perturb kappa_w *multiplicatively*
around its production value 351.7 using the *relative* SE (SE/coef = 0.2003/0.1793 = 1.117), i.e.
`p(idx_kw) = 351.7 * max(0, 1 + 1.117*randn())`. Then re-run and re-report the Q7 band and the
band-width attribution. The pin-centring conclusion (44th pct) may survive, but the "wage channel
is damped / bands robust to kappa_w" narrative must be re-derived, not asserted.

---

## Secondary observations (not fail-blocking)

- **omega_lh delta-method under-specified [inferred]:** omega_lh=a2/(a2+a3) is a ratio; a proper
  delta-method SE needs SE(a3) and cov(a2,a3), not just SE(a2)≈0.040. The reported 0.072 is
  plausible but the derivation shown ("delta-method from a2 SE") is incomplete. Low IRF leverage,
  so low priority — but the report slightly over-states the rigor of this SE.
- **Independent-normals shortcut** is disclosed and acceptable per the brief; the report correctly
  frames the fan as a lower bound on joint-posterior uncertainty. No objection.
- **alpha_i SE=0.10 [assumed]** honestly flagged. Fine for a diagnostic.
- **Verification evidence:** the run log is embedded in the report txt (N=50, 0 bad, Generated
  timestamp, per-quarter table). The from-scratch baseline reproducing the -0.339 pin is genuine
  evidence, not merely asserted. Good — except that this evidence is itself built on the
  mis-scaled kappa_w, so "0 bad draws / stable" is partly because the near-zero kappa_w removes a
  feedback channel that could otherwise stress stability.

---

## Bottom line

The machinery, SE sourcing, GN-ih remint, sigma_nm cascade, pin reproduction, and all doctrine
gates (no commits, no promotion, no unauthorized mod edits, closed items untouched) are correct
and the report is honest about its documented shortcuts. But the single most-uncertain parameter
in the whole exercise — kappa_w — is injected ~191x too small because the x100 fraction→percent
bridge was dropped, which both de-centres the fan from the production model and hollows out the
report's central "robust to wage-Phillips uncertainty" finding. That is a concrete, actionable
units-doctrine defect and it drives the FAIL.
