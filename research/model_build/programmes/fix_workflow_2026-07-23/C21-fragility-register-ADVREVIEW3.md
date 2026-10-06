# C21 Fragility Register — Adversarial Review (Round 3, of repair-2)

**Date:** 2026-07-24
**Reviewer role:** adversarial (econometrics + repo-doctrine)
**Verdict:** FAIL (one concrete, actionable defect: the repair-2 fix was applied to the report prose and the
per-channel note but NOT to the runner's printed rationale, so the delivered `results.txt` still asserts the
exact cross-spec comparison repair-2 claims to have removed. The numerics and conclusions survive.)

---

## What I verified is CORRECT (survives)

**Numerics — real, reproduced, not asserted-only.**
- R2 eig band 1.088043 = 1/beta_uip·(1+1e-3) reproduces from live disc params (already re-derived in ADVREVIEW2).
- SS residual 4.441e-16 both regimes; R0 baseline −0.3388%@Q7 (eig 1.000000); R2 −0.3861%@Q7 (eig 1.087546).
- alpha_c_r headline FAIL is large and unambiguous: R0 trough −2.16%/−2.47% (band 2%), R2 eig 1.124/1.133
  (band 1.088) — genuinely load-bearing in both regimes. Correct.
- beta_cl=0.80 additive-spec results (R0 +0.179%, R2 +0.240%) reproduce results.txt lines 27/44.

**Doctrine — CLEAN.**
- No au_pac.mod edit by C21. The 96-line working-tree au_pac.mod diff is entirely from parallel items
  (D27 dead-object pruning of `pv_*_aux`/`a_ib_*`/`a_rKB_i`/retired `beta_s_perm`/`beta_px`/`alpha_pcom`;
  A6 fiscal literals `alpha_tauG_y`/`alpha_bG_y`/`rho_wealth_smooth`). None of the six C21-tested parameter
  values changed in-tree; overrides are in-memory `set_param_value(pnm,fval)` (run.m:144) restored
  `set_param_value(pnm,bval)` (run.m:157). Only file write is to results.txt (run.m:70). No mod write.
- No commit/stage/stash/push. No promotion (§9 = none). Closed items untouched (beta_s_tot=0.0003
  referenced as-live only; no theta_cost/lambda_hyst/kappa_nfa touch).
- Production param values grep-confirmed at current lines: alpha_c_r=0 (:1250), beta_cl=0.03 (:4063),
  beta_ct=0.02, psi_dw=0.0 (:1532), psi_qm=0.0 (:1448), b3_ih=0.2179 (:3997). Additive c_hat load with
  wealth separate confirmed at au_pac.mod:2000; no `wt_H_real_gap − wealth_gap` netting anywhere.
- The netted-vs-additive spec distinction is factually correct: scoping note (WEALTH_INCOME_...2026-06-19.md
  lines 37, 53, 95-97, 202) documents the +0.59%@Q31 sign-flip under the **netted** candidate
  `beta_cl*(wt_H_real_gap(-1) − wealth_gap(-1))` routed into the LR target, which the NET VERDICT rejected.
  Production ships the additive form. Verified verbatim.

---

## THE DEFECT (must_fix): the delivered artifact still contains the cross-spec framing that repair-2 claims to have removed

Repair-2's own SUMMARY and report state the fix as: *"The 0.25% gate threshold was also incorrectly
justified as 'below the scoping +0.59%' … it is now documented as a heuristic 2.3x baseline rebound only,"*
and §7.2/§8/§3 of the report do reframe it. ADVREVIEW2's must_fix (its consequence #2) was precisely that
`HUMP_THRESH=0.25%` was justified by a cross-spec comparison to the netted-spec +0.59% figure.

**But the delivered `C21_fragility_register_results.txt` still prints the exact cross-spec comparison:**
- results.txt:13-14 — *"Overshoot gate rationale: HUMP_THRESH=0.25% ~ 2.3x baseline rebound; **far below the
  documented beta_cl=0.80 hazard (+0.59%@Q31 from scoping; the sign-flip concern).**"*
- results.txt:76 — *"HUMP_THRESH=0.25% chosen as ~2.3x baseline rebound; **below scoping hazard
  (+0.59%@Q31).**"*

These come from the runner source lines 94-95 and 248 (`pp(...)` calls), which were NOT edited in repair-2.
The implementer fixed only the per-channel note (run.m:105) and the report prose, and explicitly stated
"results.txt is unchanged — the numeric output was already correct from repair-1." Because the runner was
not rerun (and the offending strings are print rationale, not numerics), the standing artifact that a future
vintage maintainer will read **directly contradicts** the report's central repair claim and re-commits the
ADVREVIEW2 defect. This is the standing register the item is supposed to deliver; its own header and footer
still tell the reader the 0.25% gate is calibrated as "far below the documented +0.59% hazard," i.e. the
cross-spec comparison against a rejected different loading form.

This is concrete, actionable, and documentation-level: edit run.m:94-95 and run.m:248 to drop the "far
below the documented beta_cl=0.80 hazard (+0.59%@Q31)" / "below scoping hazard (+0.59%@Q31)" clauses and
state the threshold as a heuristic 2.3× baseline rebound for the **additive** spec only (matching the
already-corrected per-channel note at run.m:105), then rerun so results.txt reflects it. No au_pac.mod
change, no promotion.

---

## Secondary (not independently blocking, fix while in there)

1. **Wrong line-ref `au_pac.mod:1951` persists.** The report (lines 109, 187, 227, 228) and the runner
   header (run.m:20) cite the additive c_hat load at `au_pac.mod:1951`. The actual location is
   **au_pac.mod:2000** (line 1951 is an unrelated trends comment). ADVREVIEW2 already gave the correct :2000
   on the same day; repair-2 retained :1951. Since the grep-confirmed "additive, no netting" claim is
   load-bearing, the citation should point at the right line. (au_pac.mod is being edited concurrently so
   absolute line numbers drift — but :1951 was already wrong at ADVREVIEW2 time.)

2. **New causal story mildly over-claimed at one spot.** The report correctly hedges the netting-causality
   as [inferred] in the Evidence Classification (line 233) and Fragility Summary. But §7.2 (report line 187)
   says *"The correct explanation is the loading form difference: [stated]."* The spec **difference** is
   [stated] and verified; that the netting is the **cause** of the sign-flip's disappearance is [inferred]
   and unproven. In fact the scoping note's own stated root cause of the +0.59% sign-flip (2026-06-19.md
   lines 53 & 202) is the `wt_H_real_gap→yhat_au` loop via `alpha_wtH_y=0.50` — which is present in the
   ADDITIVE production spec too (au_pac.mod:2000 loads beta_cl*wt_H_real_gap(-1); loop at :3468 with
   alpha_wtH_y=0.50 at :4138). Repair-2 has not reconciled its "the netting is why it doesn't reproduce"
   claim with the scoping note attributing the hazard to the loop, not the netting. The honest and safe
   statement is: the two specs differ (verified fact); the additive spec at beta_cl=0.80 does not sign-flip
   at H=400 (verified fact); *why* is not established (the netting hypothesis is [inferred], and is in mild
   tension with the scoping note's own loop-based root-cause). The report is ~90% there via its [inferred]
   tags; §7.2's "[stated]" tag on "the correct explanation" should be softened to [inferred].

---

## Bottom line

The item is analytically sound and doctrine-clean; alpha_c_r=0 as a genuinely load-bearing constraint is
the correct, well-evidenced headline. It FAILS this round only because the repair-2 fix that ADVREVIEW2
required — removing the cross-spec "below the +0.59% scoping hazard" justification for the 0.25% gate — was
applied to the report and the per-channel note but **not** to the runner's header/footer rationale prints,
so the delivered `results.txt` (the standing artifact) still asserts exactly the framing the repair claims
to have deleted. The report's statement that "the runner channel note for beta_cl was updated" is true but
incomplete: it papers over the two un-updated `pp` rationale lines that also land in results.txt. Fix is a
2-line runner edit + one rerun (or, if no rerun is desired, edit the two runner strings and hand-edit the
two corresponding results.txt lines to match, noting no numerics changed).

## Evidence classification
- [stated] results.txt:13-14 and :76 print the cross-spec "far below the documented +0.59% hazard" framing;
  source at run.m:94-95 and :248 (verified by grep, both files).
- [stated] Additive c_hat load is at au_pac.mod:2000 (line 1951 is a trends comment); report+runner cite :1951.
- [stated] au_pac.mod diff is D27/A6 parallel items; no C21 param value changed in-tree; overrides in-memory.
- [stated] Netted +0.59% vs additive production distinction is correct (scoping 2026-06-19.md:37,53,95-97,202).
- [inferred] The netting (not the shared alpha_wtH_y loop) is the cause of the sign-flip non-reproduction —
  unproven and in mild tension with the scoping note's own loop-based root cause; report §7.2 over-tags it [stated].
