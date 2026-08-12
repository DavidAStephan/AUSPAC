# FINAL SYNTHESIS — AUSPAC fix-fleet workflow (2026-07-23/24)

27-item implementation + adversarial-review fleet over the recommendations from the
2026-07-23 RDP/au_pac.mod review. Haiku/Sonnet implementers, Opus econometrics reviewers,
final verification by Fable (this document; the dedicated fable-verify agent was cut for
usage reasons — verification below was performed in the main session instead).

**NOTHING WAS COMMITTED. NO COEFFICIENT WAS PROMOTED INTO au_pac.mod.** All changes sit
unstaged in the working tree; all re-estimated coefficients are report-only pending human
sign-off (§3).

---

## 1. Gate verification (independent, 2026-07-24 ~10:00)

`matlab -sd dynare -batch "check_bk_var"` re-run on the post-fleet tree (i.e. WITH the
A6 literal-naming and D27 pruning edits to au_pac.mod):

- **GATE PASSED**: backward=1, max|eig(T)| = 1.000000, SS residual 4.441e-16 (unchanged),
  nom_ok=1, all non-monetary coverage reverts.
- Monetary IRF **bit-consistent with pins**: yhat_au −0.3388% @Q7 (pin −0.339),
  pi_au −0.0578 (new pin −0.058), pi_w −0.1063 (new pin −0.106), s_gap −0.6241 @Q6.
- Dimensions now **404 endo / 92 exo / 657 params** (405→404 from D27 pruning).
- `CURRENT_IRF_PINS.txt` diff is pure additions; every pre-existing pin untouched (A8
  verified match before adding; independently spot-confirmed above).

## 2. Scoreboard

**25 of 27 items completed and adversarially reviewed. 2 casualties of the crash/limit
interruptions:**

- **C15-erpt-free-weights: NO FINAL REPORT** — the one genuinely missing deliverable.
  The ERPT-asymmetry stress test (free AU cointegrating weights vs FR-BDF-imposed) still
  needs a run. This was ranked high (it tests the paper's headline pricing claim).
- **B14-beveridge-bfill: PARTIAL** — sensitivity grid completed and on disk
  (`bev_bfill_sensitivity_results.txt`), final report/repair never ran. Grid result:
  b_fill_n=0.10 cuts the monetary u-response 0.0885→0.0379pp (−57%) while deepening
  yhat only −0.3388→−0.3441; kappa_theta is inert on these margins; max|eig|=1.0 at all
  six points. Data identification of b_fill_n remains open (ABS Labour Account hires).

## 3. PROMOTION QUEUE (ranked by evidence strength — human decision required on each)

1. **b0_m_ne 0.0618 → 0.0480 (t=−2.01), b1_m_ne 0.2320 → 0.0804 (t=1.08, insig) or 0**
   [A1] Strongest case: au_pac.mod carries PRE-FIX values from the wrong-series bug,
   re-transcribed by commit 0a1c195 under a false "matches current data chain" claim
   (stale cached results file). Verified via two independent read paths, results now on
   disk (results_imports_dl.txt, 2026-07-23 18:37). Judgment call: zero b1 or keep 0.0804
   (pre-COVID subsample gives 0.2003 t=2.23). Cascade: mod edit → check_bk_var →
   check_tier3_sync → repin. **No belief regen needed.**
2. **b0_ih 0.2974 → 0.5397 (t 3.88 → 10.27)** [B12] The 2014Q4 sample truncation was
   ruled NOT deliberate; extending through 2023Q4 nearly doubles the housing ECM speed
   with a large significance gain. Faster-than-FR-BDF is economically defensible for AU.
   Cascade: PAC block → chi/GN re-mint → h-vector check → repin. Verify growth-neutrality
   adding-up on promotion.
3. **rho_wtH 0.50 → 0.766 (t_NW=13.98, stable across 3 specs)** [B9] Clear case within
   the household income block. Also from B9: b_HtM_tr and alpha_tr_u estimable and
   significant (see report); **alpha_wtH_u calibrated sign (+0.30) flagged economically
   suspect** (labour income should fall with unemployment; +ve belongs to transfers) —
   review before any promotion. rho_tr 0.50→0.21 borderline (t=1.88). Placeholder shock
   stds eps_prop/eps_fw remain unestimated (eps_fw → estimate_fin_wealth_layerB.m).
4. **rho_ustar 0.97 → ~0.993, rho_pop 0.95 → ~0.558** [B10] Point estimates corroborated
   by independent reproduction; SE framing was corrected during review (HP-trend AR fits
   understate uncertainty — treat as anchors, not tight estimates). rho_pop's big drop is
   the eye-catcher; adjudicate against the demographic-trend design intent before touching.
5. **Wage-Phillips estimator bug fix (housekeeping, then re-adjudicate lambda_w)** [A3]
   See §4 — fix the four scripts regardless; whether corrected-constrained lambda_w≈0.498
   (vs production 0.356) warrants promotion depends on the unresolved provenance dispute.
6. **Fiscal ECM calibration** [C20] Grid sweep run, anchored at Q4=+0.39%; current
   (rho_g=0.85, b0_g=0.05) sits inside the defensible envelope; recommendation retained
   in report — low urgency.
7. **DO-NOT-PROMOTE confirmations**: A4 CPI energy seasonal deltas sub-threshold
   (attenuation hypothesis REFUTED — RDP flag E.3-3 can be softened); C19 phi_fo=0.70
   robust across {0.6,0.7,0.8}; B13 native fraction re-estimation DEFERred (needs IV/SVAR
   for sigma_q; all existing x100 bridges verified correctly placed); A2 saving fix
   already live (cdaf997), re-run reproduces pins to the digit; A3 AWE flag E.3-4
   premise REFUTED (retire from RDP); D24 shrinkage: AU wants b0≈0.42–0.60 vs imported
   0.096 (half-life 6.9q → ~1q) — economically contentious, treat as evidence not a
   promotion; D25 capital-share reconciliation: design/staging doc only.

## 4. NEW FINDINGS beyond the original 27 (the fleet's discoveries)

- **dln_prod log-of-logs bug in FOUR wage-Phillips estimators** [A3 review]:
  `estimate_wage_phillips{,_constrained,_pv,_constrained_precovid}.m` compute
  log(log_Q/log_N) instead of diff(log_Q − log_N). Corrected constrained QP gives
  lambda_w=0.4979 / kappa_w-pre-rescale=0.0657 vs production 0.356/0.3432.
  **Unresolved provenance dispute**: implementer says production values came from the
  separate ESAT-BVAR RE-LAND path (bug-independent); Opus reviewer traced commit 061fcb7
  to the buggy constrained estimator. ADJUDICATE BEFORE ANY WAGE-BLOCK WORK. Fix the four
  scripts either way.
- **Stale re-transcription with false verification claim** (A1, commit 0a1c195) — root
  cause: the dl estimator printed to stdout only, never wrote a results file, so the
  checker read a stale cache. Now remediated (writes results + vintage snapshot).
- **C16 commodity-currency: the de-double-counting claim does NOT hold quantitatively.**
  Model-implied AUD/pcom_gap elasticity is +0.019 at Q1 vs reduced-form +0.062 (3x
  undershoot at the natural comparison horizon), overshooting at Q4+. The RDP's "the
  endogenous channels deliver it" defence of beta_s_tot=0.0003 needs rewording: the
  model redistributes the response across horizons rather than matching the RF impact.
  (beta_s_tot itself stays 0.0003 — closed item; this is a documentation/framing fix.)
- **C21 fragility register**: alpha_c_r=0 is confirmed LOAD-BEARING (fails both regimes
  at free estimate −0.95/−1.10; any sensitivity work must stay in −0.05..−0.30);
  psi_dw passes both regimes at tested values (historical hazard did not reproduce —
  the runner tests a different loading form; noted in report); third channel negligible
  even at 5x. Standing runner: `C21_fragility_register_run.m` — re-run each vintage.
- **C18 uncertainty bands**: pinned monetary trough −0.339 @Q7 sits ~50th percentile of
  its own 16–84 band (N=50 draws, kappa_w perturbed multiplicatively after a review-caught
  x100-bridge bug in the first draft). Machinery: `irf_uncertainty_bands.m`.
- **C17 regime ordering ROBUST**: VAR < MCE < HYBRID never flips across alpha_s_uip
  x{1,2,4} in the forward branches (VAR-MCE gap grows 0.040→0.091pp). Caveat: HYBRID
  x2/x4 marginally exceed the Tier-3 eig-band (not production-certifiable there).
- **C23 peer benchmark**: RBA Bulletin 2025 range MARTIN −0.30..−0.45, DINGO −0.50..−0.60
  per 100bp; AUSPAC −0.34..−0.39 sits inside. Do NOT cite the −0.80 RDP 2019 figure
  without primary-source verification.
- **D26 OOS honesty**: quarterly-origin scheme beats RW in 12/16 cells, but on the
  strict annual-origin external variables the model beats NEITHER RW nor AR(1) (0/6) —
  both tables belong in any validation section, not just the favourable one.

## 5. What landed in the working tree (all unstaged)

- `dynare/au_pac.mod` — A6 literal naming (alpha_tauG_y, alpha_bG_y, rho_wealth_smooth)
  + D27 pruning (pv_*_aux equations, orphaned SS locals, retired params, dead h-vectors);
  −53 net lines; bit-identity gate-verified twice.
- `dynare/CURRENT_IRF_PINS.txt` — +9 pins (4 nominal monetary, 2 supply multipliers,
  annotations); zero edits to existing pins.
- Guard rail: `dynare/aux/check_pv_literals.sh` + `pv_literal_hashes.txt` + pre-commit
  Check D + `check_tier3_sync.sh` extension (A5). Tested both directions.
- New estimators/harnesses: `estimate_household_income_block.m`,
  `estimate_cpi_components_seasonal.m`, `estimate_bi_simplified_shrinkage.m`,
  `build_household_dsr_q.m` (DSR provenance closed), `D26_oos_harness.m`,
  `c17_uip_sweep.m`, `irf_uncertainty_bands.m`, `C21_fragility_register_run.m` (in
  reports dir), `check_gn_residuals.m`.
- Provenance: house_price_history_long.csv header + DATA_DICTIONARY/PROVENANCE_GAPS
  entries; RDP E_data.tex corrected (A2 stale bug description); S09_trade.tex CIT
  bracket fixed; NAEXKP corrupt files removed.

## 6. Blocked / data-gated (exact needs in item reports)

- **A3**: ABS 6302003 (Original, A85002157R, from 1994) would extend the CES wage-level
  splice — pipeline change, not wage-Phillips.
- **B11**: a_to_stamp/theta_stamp need state stamp-duty collections + transfer volumes
  (specified in report); other chain params bounded from in-repo data.
- **B14**: ABS Labour Account hires table for filling-friction identification.
- **C19**: ABS 5352.0 for a data-anchored phi_fo.
- **Standing reminder**: one ABS vintage refresh (raw 5206 + build_model_data) unblocks
  the pre-registered lambda_rw_lvl 0.055→0.111 re-test, the optimal-control level paths,
  and per-flag impact quantification.

## 7. Loose ends / cleanup

1. C15 needs a fresh run (single worktree agent; highest-value missing analysis).
2. B14 final report + b_fill_n identification attempt.
3. **check_gn_residuals triplicated** (`./`, `dynare/`, `dynare/check_gn_residuals_new.m`)
   — keep one (dynare/), delete two.
4. Some review evidence lives in session scratchpads (A3 flagged) — durable numbers are
   in the reports; re-derive rather than chase scratchpad paths.
5. lambda_w provenance dispute (§4) — adjudicate.

## 8. Suggested commit grouping (drafts — nothing committed)

1. `fix(guard): PV-literal checksum gate (pre-commit Check D + tier3)` — A5 files.
2. `refactor(model): name live fiscal/wealth literals; prune dead objects — bit-identical
   (gate-verified, dims 404/92/657)` — au_pac.mod + D27.
3. `docs(pins): verify existing + add nominal/supply-multiplier pins (A8)` — pins file.
4. `fix(data): provenance — house-price header, DSR builder, NAEXKP removal, RDP E/S09
   corrections` — A7/A2 files.
5. `feat(estimation): household-income, CPI-seasonal, BI-shrinkage estimators + OOS/
   fragility/uncertainty harnesses (report-only, no promotion)` — new .m files.
6. Promotion commits (b0_m_ne, b0_ih, rho_wtH, …) — ONLY after human sign-off, each with
   its own gate+repin cycle.
