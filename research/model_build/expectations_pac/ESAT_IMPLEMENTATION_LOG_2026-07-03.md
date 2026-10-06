# E-SAT re-estimation — implementation log (running)

**Basis:** research/model_build/expectations_pac/ESAT_IMPROVEMENT_SCOPING_2026-07-03.md, user-ratified 2026-07-03 with one
amendment: not bound to the simulation-free technique — the FR-BDF/ECB-MC-faithful **NIW Bayesian
SUR via two-block Gibbs** is adopted (posterior mean of retained draws = production write-back;
hard truncation on draws for sign/stability/monotonicity replaces asymmetric shrinkage).

## Locked design decisions
1. **Units:** estimation is percent-native; conversion to model units happens at transcription
   (consistent with the repo's SHOCK-STD doctrine). The live belief block keeps model units —
   scoping E1 is implemented as an estimator/transcription layer, NOT a model rescale (risk cut).
2. **Scope of re-estimation:** the 9 core companion rows (yhat_nm IS, q_m, nmk, dw, us, pi, u, i,
   + i_lag slot). The auxiliary target states (c_hat, yh_ratio_hat, wt_H, PAYG) keep their own
   estimators' laws. Live reads (piQ, pi_m, dln_pcom) enter the pi row as exogenous regressors.
3. **Functional form change:** triangular contemporaneous ordering [sector gaps, pi, u, i]:
   u-row gets the CONTEMPORANEOUS GVA gap combination; i-row gets CONTEMPORANEOUS u. Recursive
   triangular system => unit Jacobian => equation-conditional Normal likelihood exact; Gibbs SUR
   applies unchanged. In Dynare aux generators: var_model(structural) — get_companion_matrix
   reduces by A0^{-1}; patch pipeline unchanged.
4. **Priors:** each row centered on the CURRENT production law converted to percent units
   (policy row centered on the LIVE Taylor rule: LR 0.644 %/q per pp => beta_u prior mean
   0.0966 = 0.644*(1-0.85) at the unnormalized belief convention; alpha_i prior 0.3001*(1-0.85)
   ... NOTE: current belief row applies loadings RAW, keep that convention, prior mean = live
   LR x (1-a1_i)). Minnesota-style tightness: own-lag sd 0.2, cross terms 0.5x, exogenous 1x;
   global tightness lambda on grid {0.1, 0.2, 0.5} scored on companion pseudo-OOS.
5. **Retention filters on draws:** max|eig(companion)| < 0.99; monotone b_i IRF (Fix-C);
   kappa_pi_belief >= 0. Report retention rate.
6. **Fiscal state (E4):** IN scope, second commit: b_g AR(1) driven by eps_g (shared with live),
   entering the IS row; observable counterpart = govt-demand growth gap (dln_g - g_g cumulated or
   the fiscal gap used by the g-block estimator).
7. **kappa_w re-land is MANDATORY post-regen** (pv_u_gap scale changes with the new companion);
   same arithmetic as the 34.32 restoration: kappa_w = estimated slope 0.3432 x (contemporaneous-
   gap / pv_u_gap variance-consistent rescale under the NEW companion) — compute the PV-vs-contemp
   scale ratio from the new literal and document.
8. **Fix-C:** a1_i stays CALIBRATED at 0.85 (not estimated) — the monotone-AR term-structure repair
   is architecture; the estimated i-row updates alpha_i/beta_u_belief legs only.

## Deliverables checklist
- [ ] data/prepare_esat_system_data.m (9 states + reads + dummies, percent, 1993-2024, harness-style)
- [ ] data/pac_blocks/estimate_esat_bvar.m (Gibbs NIW SUR, priors, filters, lambda grid + OOS score,
      writes results_esat_bvar.matport.txt with BOTH percent-native and model-unit tables)
- [ ] transcribe -> au_pac.mod b_* block + 6 aux generators (+ structural A0 form)
- [ ] regen cascade (regen_hpac / patch_hpac / build_pv_var / patch_pv / check_belief_sync)
- [ ] kappa_w re-land + gates x3 + IRF battery + diff review
- [ ] E4 fiscal state (second pass, same cascade)
- [ ] paper 3.1/3.5 re-pin + PDF; memory update

## Progress log
- DONE: estimator (2 runs: free, then imposed-prior sigma_q + relaxed Fix-C filter -> retention 100%), transcription (.mod + 6 aux, structural A0, alpha_i_belief), regen chain (sync 14/14), kappa_w re-land 264.4 (pv_u=0.1298 contemp-u scale), gates x3 PASS, regime-coherent nominal IRFs (pi_au -0.046/-0.045/-0.043), paper 3.1/3.5 re-pinned + PDF.
- DEVIATIONS from scoping: units unification implemented at the ESTIMATION layer (model keeps two-class doctrine); sigma_q = live-consistent CALIBRATION 0.0042 (three-way identification call, in-code note); lambda grid scored by sensitivity report, not OOS (documented).
- DEFERRED: E4 fiscal belief state (design in section 6 above; needs +1 state in model+aux+companion, eps_g share, FULL regen incl. a fresh kappa_w scale recompute via diag_pv_u_scale.m, gates, paper Table 3.1b/c updates). Also pending: chapter-level IRF prose re-pin under the new companion (repin_run.sh + prose pass -- headline monetary numbers moved again).
