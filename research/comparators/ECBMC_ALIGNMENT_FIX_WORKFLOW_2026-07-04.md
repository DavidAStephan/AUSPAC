# ECB-MC Alignment Fix Workflow — 2026-07-04

> **EXECUTION RECORD (same day, evening).** All stages executed sequentially, each gate-verified
> and committed:
> - **Stage 0 DONE** (5590b72): check_pac_restrictions.m guard (10/10 PASS), tau_G comment fix,
>   trade-elasticity estimation caveat.
> - **Stage 1 DONE** (80f1711): estimate_ecbmc_alignment_stage1.m. **G1 BORDERLINE** (labour share
>   ADF −2.36 vs −2.58@10%, EC speed 0.111); **G2 FAIL** (NW/GDP ratio I(1) ADF −0.24, dln_c
>   loading t=0.31); **G3 PASS** (a_n_rw −0.062, t=−3.03); **G4 PASS** (NEW ABS 6457 import fuel
>   series 6013004 pulled via SDMX; beta_fp=0.925 t=6.1, idio std 11.4%/q).
> - **Stage 2 DONE** (faca0de): H1 ln_rw_level labour-share anchor landed SMALL per G1
>   (lambda_rw_lvl=0.03; promote toward 0.111 when cointegration firms up) + S4 a_n_rw=−0.0159.
>   ACCEPTANCE: eps_w labour share peaks +1.08% and FULLY REVERTS (half-life ~18q; was permanent).
>   pQ-side ULC leg deferred (one EC anchors the single I(1) wedge).
> - **Stage 3 DOWNGRADED per G2 FAIL** (1f0e58c): ECB-MC wealth-LEVEL anchor is DATA-REJECTED for
>   AU; the reverting wealth_gap design is ratified. Disclosure at a_c_w; no machinery.
> - **Stage 4 DONE** (a8c08ae): p_fuel_usd/aud_level split (beta_fp estimated + eps_pfuel);
>   pi_m_e/p_M_e_star re-pointed; export side keeps the commodity index. i_au moment 8.79x→5.26x.
> - **Stage 5 DONE** (887cee5), **S2 REVISED to final form in the close-out pass**: F8 w_x_ag=0.10
>   ag-export slice (trend-safe: all legs at g_y) stands. The Stage-5 (p_M−p_C) import form and a
>   close-out attempt at the export analog (pcm_aud−pQ_cyc) were BOTH probe-rejected for NOMINAL
>   CONTAMINATION: the belief-anchored domestic VA price passes only theta_rer/(b0_pQ+theta_rer)
>   ≈2.5% of a permanent nominal depreciation (eps_e_perm, the model's purely-nominal FX component),
>   so raw relative-price levels shift trade VOLUMES permanently on a nominal shock (export level
>   +3.9%/10% eps_e_perm under the rejected form). FINAL FORM: imports = RER leg (real switching,
>   Dutch disease) + the deflator's OWN EC RESIDUAL (p_M − p_M_star)/100 (gamma_m_pne=−0.40,
>   gamma_m_pe=−0.19) — stationary under ALL shocks by construction, keeps eps_pm_ne/eps_pfuel
>   expenditure switching, restores eps_e_perm neutrality. Exports keep the RER form; the
>   definitive S2-exports wall is the nominal pass-through (trending-target territory), NOT the
>   missing non-resource deflator (in-file comment corrected). Moment consequence: the transient
>   s_gap 3.24× reading was an artifact of the rejected form; final 3.97× ≈ the ratified ~4×
>   property. yhat 2.14×, i_au 5.28× (fuel-split gain survives).
> - **Stage 6 RESOLVED as documentation**: CPI food/energy/trad components are zero-feedback
>   reporting identities (level ECs there change nothing live); pi_g's drift is upstream-anchored
>   by Stage 2's wage-level EC (its pi_w−dln_prod input is now level-anchored vs piQ_dom).
>   a_ih_uc re-identification stays queued for the next estimation refresh.
> - **Stage 7**: repin_run.sh artifact battery re-run against the post-stage model (fresh gate
>   reports, regime IRF CSVs, probes, permanent-FX); the PROSE re-pin of the paper against these
>   artifacts remains the standing open item (per the deep-review queue), now also covering
>   kappa_w=351.7, w_okun_*, n_hat, F7/F7b, ln_rw_level/a_n_rw, the fuel split, and the trade
>   re-point.
> Net moment trajectory across the day (vs the 2026-07-04 morning HEAD): yhat 2.10→2.00,
> s_gap 3.64→3.24, i_au 8.76→5.22, pi_w ~1.0 held — every ratified-hot moment moved TOWARD data.

Sequential implementation plan for the findings in
research/comparators/ECBMC_COMPARISON_GAPS_VS_LEVELS_2026-07-04.md. Design goals: estimation-before-imposition
(project policy: impose theory targets, ESTIMATE speeds/SR, calibrate only if unidentified),
one stage = one commit = one full gate battery, regen batches minimized, every stage individually
revertable, and explicit fallbacks so a data rejection downgrades a stage instead of blocking the
pipeline.

## Global rules (apply to every stage)

- **Battery** per stage: `check_bk_var` + `check_bk` (hybrid) + `DYN_FLAGS=-DREGIME=1 check_bk` +
  `check_identities` + `check_moments` (diff vs the prior stage's committed report) +
  `check_belief_sync` whenever au_pac.mod or any aux generator changed.
- **Regen recipe** when companion states/laws change: edit aux generators in step → `regen_hpac` →
  `patch_hpac('--write')` (now covers all 6 blocks incl. pac_ib_m) → `build_pv_var` + pv splice →
  `diag_pv_u_scale` → re-derive kappa_w if lambda moved → `check_belief_sync` must PASS.
- **Stop-loss**: REGIME=1 max|eig| stays ≤ 1.088043 band; moment ratios within ±20% of the prior
  stage unless the change is the intended effect (state which moment is expected to move, in the
  commit message, BEFORE running).
- **Units doctrine**: every new cross-class term gets an explicit ×100 or /100 bridge with an M4-style
  comment. Every new permanent ([D]-class) driver added to a PAC target MUST be mirrored in that
  block's netting bracket (c-PAC :1859-style) — Stage 0's guard automates the check.
- **Rollback** = `git revert` of the stage commit (no cross-stage entanglement by construction).

---

## STAGE 0 — Guards & hygiene (zero dynamics; cheapest insurance first)

**0a (S1) Cointegration-restriction guard.** New `dynare/check_pac_restrictions.m` (text-parse
asserts, check_belief_sync style):
- `a_c_y == 1 − rho_c_aux`, `a_ih_y == 1 − rho_ih_aux`, `a_n_y == 1 − rho_n_aux` (tol 1e-12);
- `ib_hat` law literally of the `(1−rho_ib_aux)*(…)` form; `kappa_pac_ib/ih` match the
  b0(1−ρ)/(1−(1−b0)βρ) formula from the declared b0/rho values;
- **(S5) netting-bracket consistency**: the `h_pac_c_var_c_hat_lag_1` bracket string equals
  `c_hat`'s anchor expression term-for-term; mining target-lag proxy consistent with `ib_m_hat`'s
  cyclical leg; employment leaf-netting lists (ln_N_nmk/m/ag) each contain the full trend-netting
  term set (lambdaN, pop, emprate, lfp, hours [, nmk_trend]).
**0b (S9)** Fix the stale `:3067` comment (tau_G IS live via b_G → cp_gap → i_10y since W5/F7).
**0c (S11)** Add the beta_x/beta_m trend-bias caveat to the estimation notes (doc only).
**Verify:** new guard PASSES on current code; model bit-identical (comments only). COMMIT.

## STAGE 1 — Estimation pass (data verdicts only; no model edits)

All estimators read via get_series (ABS policy). Each writes a results_*.txt verdict. COMMIT as a
batch. These verdicts GATE stages 2-4; a rejection downgrades the stage per its fallback.

- **1a (→H1 wage leg)** `estimate_rw_level.m`: build the AENA wage level (CoE/employment, the
  ratified series), ln productivity, piQ_dom-implied price level; Engle-Granger/ADF on
  ln(W/P) − ln(prod) (the real product wage vs productivity); ADL for the EC speed.
  **Gate G1**: cointegrated at 10% → Stage 2 full; borderline → land lambda_rw_lvl small-calibrated
  and 3-regime gated; rejected → disclose-only (paper note), skip the pi_w leg.
- **1b (→H1 price leg)** `estimate_labour_share_ec.m`: AU labour-share stationarity (this IS the
  H1 claim in data form) + EC speed of pQ toward ULC-level. Gate G1b analogous.
- **1c (→H2)** `estimate_wealth_level_c.m`: ABS 5232 household net wealth, deflate, de-drift to a
  wealth-to-income ratio; test ratio stationarity; estimate the c_hat loading on the RATIO level
  (design note: the ratio form is the revisit-safe version of the ratified "wealth_gap must revert"
  verdict — it carries medium-run permanence without re-introducing a raw trend).
  **Gate G2**: loading significant & right-signed → Stage 3; else Stage 3 downgrades to
  wealth-ratio state built but loaded at 0 (machinery + disclosure).
- **1d (→S4)** `estimate_n_rw.m`: real-product-wage regressor in the employment ECM (sign/size of
  a_n_rw). Gate G3: insignificant → skip S4 (ECB imposes 0.015; do NOT impose against an AU zero).
- **1e (→S3)** source the AU fuel-import price (ABS ITPI 5439 family) and estimate the
  p_M_e pass-through split vs pcom. Gate G4: series usable → Stage 4.

## STAGE 2 — H1 (+S4): anchor the labour share (the big one; ONE regen batch)

Precondition: G1/G1b at least borderline. Model edits:
1. New state `ln_rw_level = ln_rw_level(-1) + rw_gap` (SS=0 accumulator; rw_gap already ex-mining
   after F11).
2. `pi_w`: add `− lambda_rw_lvl * ln_rw_level(-1)` (estimated or gated-small); keep the flow leg
   initially (retire only if 1a says the level leg subsumes it).
3. `pQ_level_nm`: add a ULC-level EC leg `+ gamma_ulc_lvl * (ulc_level_cyc(-1) − pQ_level_nm_cyc(-1))`
   where `ulc_level_cyc` is a de-drifted ULC accumulator (accumulates dln_ulc − pi_ss_au; exact SS
   arithmetic to be pinned at implementation — must be SS-0 against the pi_ss_au-trending pQ).
4. **(S4, if G3 passes)** `n_hat`: add `a_n_rw * ln_rw_level(-1)` (labour demand dented by the wage
   LEVEL, the ECB-MC −0.015 analog).
5. Aux generators: mirror the pi_w/piQ_hat/n_hat law changes (pi_w_gap and piQ_hat are companion
   states) → FULL regen batch → kappa_w re-derivation via diag_pv_u_scale (expect lambda to move).
6. 3-regime gating on all new legs; REGIME=1 recursions unchanged in form.
**Targeted probes** beyond the battery: permanent eps_w IRF — ln_rw_level must REVERT (labour share
stationary; this is the acceptance criterion); permanent markup (eps_pQ_nm level variant) — same;
monetary IRF within stop-loss; pi_w moment ratio ~1.0 held.
**Fallback:** any BK/moment failure → set lambda_rw_lvl = gamma_ulc_lvl = a_n_rw = 0 (states stay,
gated), commit machinery + disclosure, mark H1 "built, data/stability-gated".

## STAGE 3 — H2: wealth stock into consumption

Precondition: Stage 2 committed (so netting-guard covers the new bracket edit pattern); G2 verdict.
Model edits:
1. `wealth_ratio_cyc` de-drifted accumulator: revaluation leg (chi_ph·dln_ph + financial-return
   proxy) + net-saving flow − income growth (exact composition from 1c; pattern = ln_ib_m_cyc /
   pcom_bar trend+EC+gap triple, with a slow EC to its own mean to enforce ratio stationarity).
2. `c_hat`: add `a_c_wl * wealth_ratio_cyc(-1)`; because this is a permanent-carrying [D] driver,
   EXTEND the h_pac_c netting bracket in the same edit (F9 pattern) — Stage 0 guard will fail loudly
   if forgotten.
3. aux_consumption var_c: mirror; regen batch (c-block only changes, but run the full 6 + sync).
4. Retire or keep the old `wealth_gap` leg per 1c (avoid double-counting the housing-wealth channel
   from B2 — reconcile with kappa_debt net-equity design before landing).
**Probes:** permanent house-price shock → consumption LEVEL shifts and persists (acceptance);
gap-reversion of yhat_au intact (the original fear that gated kappa_nfa); monetary IRF stop-loss.
**Fallback:** a_c_wl = 0 gated machinery + disclosure.

## STAGE 4 — S3: separate oil/fuel import price (isolated, no regen)

New exogenous `p_fuel_usd_level` (AR/RW per 1e) replacing pcom in `p_M_e_star_level` only
(p_X_star_level keeps pcom). dln_pcom companion state untouched → NO regen. Battery + a commodity
IRF probe: export boom no longer lifts the energy-import deflator 1:1. COMMIT.

## STAGE 5 — Trade target re-pin (S2 + the deferred F8, ONE C1-class pass)

Both edits change ln_x_eq/ln_m_*_eq trend arithmetic → do them together, once:
1. (F8) `+ w_x_ag * ln_Q_ag` slice in ln_x_eq (drought → exports).
2. (S2) re-point the competitiveness legs at the model's own relative price levels
   (`p_M_ne_level − p_C_level` for imports; export-side analog), retiring the pure-RER legs or
   re-weighting per what the deflator ECM speeds imply.
3. Re-derive the target trend arithmetic (the (1−w_x_res−w_x_ag)·beta_x·g_world + w_x_res·g_qm +
   w_x_ag·g_y = g_x pin) — document in-file; verify with a 400q deterministic sim: x_gap/m_*_gap
   drift < 1e-6.
**Probes:** import-deflator shock now produces expenditure switching; permanent-FX report re-run
(real-neutral at Q200 must survive); commodity IRF vs ratified +0.27%@Q21 band.
**Fallback:** land F8 alone (additive, small) and defer S2 if the re-point destabilizes x_gap.

## STAGE 6 — Opportunistic (each trivial, independent)

- (S7) level-EC legs for pi_au_food / pi_au_energy / pi_au_trad and a pi_g anchor — per-component,
  no companion contact.
- (S8) re-run the uc_h identification (a_ih_uc) with current-vintage data at the next estimation
  refresh; wire if it clears.
- (S9-programme) fiscal SFC/nominal stocks: stays on the nominal-P×Q programme backlog (known
  order-1 ceiling) — NOT this workflow.

## STAGE 7 — Paper re-pin (close-out)

Run the repin_run.sh prose re-pin ONCE at the end, covering: the industry-PAC battery (kappa_w=351.7,
w_okun_* Okun law, n_hat output leg, F7/F7b fiscal loop) + every stage landed above + the App C.2
levels/gaps census update (49/59% figures) + the H1/H2 disclosures (or their gated-fallback notes).
Then refresh check_moments_report / audit_monetary_report / paper_irf_peaks as the new committed
baselines.

## Sequencing rationale

0 before everything: the guard converts the two most dangerous silent-failure classes (restriction
drift, netting drift) into loud failures BEFORE any stage starts editing exactly those objects.
1 before 2-4: every imposition is data-gated (AENA noise makes H1's cointegration genuinely
uncertain; imposing a stylized fact against an insignificant AU estimate is the documented
kappa_w-class mistake). 2 before 3: both edit netting brackets; Stage 2 exercises the guard on the
simpler case first. 4 anytime after 1e (isolated). 5 last among model stages: highest re-pin risk,
lowest urgency. 7 strictly once, at the end.
