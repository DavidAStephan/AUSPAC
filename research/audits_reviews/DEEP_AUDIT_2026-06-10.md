# Deep audit — AUSPAC vs ECB-MC / ECB-(RE)BASE / FR-BDF-update · 2026-06-10

> ## ✅ ALL THREE HIGH CLUSTERS REMEDIATED (same day)
> - **H3 → `9e854c6`**: REGIME-0 SS branches collapsed to BGP values (36 violations → 0; the Phase-0
>   residual-gate hit was a confirmed true positive); both gates rebuilt (static-residual assert at
>   `oo_.dr.ys`, tol 1e-6 = machine precision post-H1; windowed reversion; nfa convergence test;
>   exception no longer swallowed). IRFs bit-identical in all 3 regimes.
> - **H1 → `846574f`**: all 93 h_pac params + 5 pv literals regenerated from generators synced to
>   production speeds with the belief vintage (λ_i=0.1, psi_qm=0) made explicit and reproducible
>   (`aux/regen_hpac.m` + `aux/patch_hpac.py`, idempotent); pv literals now SS-exact (deviation form);
>   false "BIT-IDENTICAL" comments replaced. Monetary trough −0.3646% → −0.3503%. During the work the
>   new gate caught a splice-truncation bug (max|eig|=6.27) — the hardened gates already paid for themselves.
> - **H2 → `491e41f`**: own-production G routed into non-market potential (θ_g_nmk = w_nm_g·w_g/w_qn_nmk);
>   expenditure identity restored (GDP +1.57% for the +6.7%-G experiment vs +0.03% before); c_hat
>   permanent-income base netted of the tax-financed slice (`ln_QN − ln_QN_g`, the balanced-budget
>   stand-in for FR-BDF's transfer rule) — without netting the gap breached the NONMON band (+4.85%).
>   All gates incl. NONMON pass; monetary IRF Δ ≈ 0.0003pp.
>
> ## ✅ ALL MED/LOW FINDINGS CLOSED 2026-06-11 (four batches, each gate-verified in all 3 regimes + NONMON)
> - **Batch A `520e3cc` (M1/M2/M3 + L2, L3-rejected)**: pv_i_uip is now the rate DIFFERENTIAL (realized
>   US gap + expected-US leg; domestic loadings unchanged → monetary s_gap calibration intact; `eps_i_us`
>   now depreciates the AUD, `eps_q_us` moves FX +0.56%); USD commodity prices converted to AUD
>   (`dln_pcom + Δe_level`) in pi_Q_m and food/energy/tradables CPI; `gamma_oil` zeroed (insig +
>   wrong-signed); `delta_trad_s` sign fixed. **L3 TESTED AND REJECTED**: quarterly relative PPP in
>   e_level flips the ratified commodity-currency response (−5.3% → +4.0%) — documented at the equation.
> - **Batch B `b7fb62d` (M4/M6 + L5/L6)**: uc_k is now the real Jorgenson user cost in uniform %/q
>   (Fisher deduction + 100×δ scale; SS 1.85→2.55 = 100×ruc exactly); PIM loadings corrected to
>   (1−δ−g)/(δ+g) (pass-through was understated 36%/49%/2×); levels_ss KY_acc uses w_ib only.
>   b2_c/rKB_hat nominal regressors documented, not changed (estimated).
> - **Batch C `17e9a69` (M9 + L8)**: mining ECM re-estimated under the LIVE rho_pcomgap=0.60 regressor
>   (b0/θ/b1/b3 = 0.1291/0.8583/0.0898/0.0891; goldens regenerated, port harness byte-identical);
>   eps_q_m/eps_ib_m stds now sourced (0.0255 / 0.0776) — the old calibrations were unknowingly at the
>   model's working scale.
> - **Batch D (M5/M7/M8 sign-offs + L4/L7/L9)**: Taylor-principle violation documented at the rule
>   (α=0.30 estimated, kept; anchoring is pibar-driven; FR-BDF anchor 1.04 named as the recalibration
>   candidate); tb_gap/nfa interpretability disclosure; M8 belief-blindness disclosure extended to the
>   four ln_QN-loading target laws; fiscal satellite: transfers made countercyclical + tau_G routed to
>   yf_H (reporting-only; FR-BDF ρ_stab rule named as the go-live prerequisite); w_iad content-
>   coefficient semantics documented (the audit's sum-to-1 expectation was mistaken — wp1044's own sum
>   is 1.278); 47 dead h_pac params deleted + 58 shadowed duplicate assignments removed (the H1
>   pattern); stale psi_dw/w_ib_m comments fixed; F5 m=1 note extended to all four MCE recursions.
>
> ## ✅ SCALE-CONVENTION FINDING RESOLVED (2026-06-11, second pass) — shock stds set properly
> **Diagnosis confirmed and sharpened.** The model is a deliberate TWO-CLASS system (per the repo's own
> `classify_scale.m` + S2.0 doctrine): real-quantity deviations are FRACTION-scale (display ×100),
> nominal rates/inflation are PERCENT/q (display ×1). The estimation layer is uniformly PERCENT
> (`estimation_data.mat`: dln_c std 1.78, yhat_au std 1.04 — matching pp data), so every estimated
> residual std transplanted into a FRACTION-class equation was ×100 too large — exactly why 1-std
> eps_nmk moved yhat_au 40× the monetary peak and S2.0 had to normalize NONMON impulses to absolute
> sizes as a workaround. **Fix (shocks block fully rewritten with per-line provenance): /100 on all
> percent-estimated stds in fraction slots** — eps_q, eps_q_us, eps_c, eps_ib_nm, eps_n_nm, eps_ih,
> eps_nmk, eps_q_dw, eps_iv, eps_ph, eps_x/m_ne/m_e, eps_g, eps_wdr, eps_y_nmk, eps_pop_bar,
> eps_dy_bar, eps_tfp_LR, eps_tau_*, eps_e_perm; eps_s set to the AUD-TWI data anchor (0.03).
> Percent-class (nominal) stds unchanged; mining pair (0.0255/0.0776) confirmed correct.
> **Validation:** new `check_moments.m` diagnostic (the moments test the stochastic structure never
> had): simulated vs data stds now O(1) — yhat_au 1.40, dln_c 1.32, pi_au 1.30, yhat_us 1.00,
> pi_w 0.61. IRFs and all gates bit-identical (stds are IRF-shape-invariant).
> **Remaining, DISCLOSED (per-shock variance decomposition; ratified-IRF couplings NOT rescaled):**
> (i) dln_ib sim-std ~5× data — eps_pcom propagating through the PERCENT-internal mining ECM into
> the fraction composite (the same hot seam that produces the validated commodity IRF; fixing the
> moment would rescale the ratified commodity transmission ×100); (ii) s_gap ~4× — percent-class
> nominal states entering the FX equation at the ratified alpha_s_uip/alpha_s_pi; (iii) i_au ~3× —
> eps_i 0.1105 with λ=0.9576 smoothing (estimated; weak endogenous rule feedback); (iv) i_10y 0.26× —
> tamed beliefs suppress long-rate variance. The cross-class coefficient reinterpretation (b2_c,
> kappa_pi, sigma_q estimated percent-on-percent, applied percent→fraction = ×100 stronger than
> their literal OLS provenance) is the project's displayed/published transmission and is now
> explicitly documented in the shocks-block header.
>
> ## ✅ CROSS-CLASS FOLLOW-UP RESOLVED (2026-06-11, third pass) — dimensional-honesty pass
> **Re-estimation judged NOT worth it, with evidence:** the L2 vintage had already run the FR-BDF
> β₃-form regression (impact Δr_LH) and got −0.0071 vs wp1044's −1.07 — single-equation rate
> sensitivities are attenuation-biased to ~zero on AU data (rates rise in booms), so a native-units
> re-estimation can only deliver honest-but-dead transmission. Instead, the accidental-×100
> mechanism was made EXPLICIT and bit-identical: the live percent→fraction couplings now carry
> an explicit /100 conversion with display-space coefficients declared as theory-anchored
> CALIBRATIONS — `b2_c = −0.71` (vs FR-BDF anchor −1.07 ✓; provenance note records both the
> attenuated OLS and the regressor-form mismatch), `a_c_i/a_c_pi = ∓4.3` (LR ≈ −2.6%/100bp vs
> FR-BDF −0.29% — the ~9× flagged; re-tuning = re-opening the ratified monetary transmission,
> a user decision), `rKB_hat` documented as approximately-correct CES by scale coincidence
> (loading 0.289 vs honest 1/uc_ss = 0.39). All 3 regime gates bit-identical
> (−0.3507%/−0.3863%); the tau-channel seam was already healed by the eps_tau conversion.
>
> ## ~~⚠ ORIGINAL FINDING TEXT (superseded by the resolution above)~~: internal scale convention
> A raw-units probe (batch C) shows the model's gap/growth deviations operate at a scale where the
> 100bp-monetary `yhat_au` response is 0.0035 raw units, while the PP-units ESTIMATED shock stds were
> transplanted unscaled: 1-std `eps_nmk` (0.824) moves `yhat_au` **40× the monetary peak**; `eps_q_dw`
> (0.239) ~6×. The 2026-06-10 audit's "shock stds verified ✓" was wrong for these — the mining pair
> (0.03/0.08) was at the right scale and the pp-estimated ones are the ~100× outliers. Interlocking
> evidence: `b2_c` −0.333 (pre-L2) vs −0.0137 (L2) on the same nominal i_gap regressor; the ×100
> display convention in every gate/report; E-SAT estimated on percent-scaled data. Resolution options:
> (a) rescale the pp-estimated shock stds /100 (changes variance decomps, not IRFs); (b) audit the
> L2 estimation data layer's scaling end-to-end; (c) formalize the units convention per variable
> (classify_scale.m exists). Until decided, stochastic-simulation/variance-decomposition output is
> not trustworthy across blocks; per-shock IRFs are unaffected.

**Scope:** `dynare/au_pac.mod` (production VAR regime + O2 hybrid), the expectations machinery (`dynare/aux/*`, frozen `h_pac`/PV weights, `data/pac_helpers/*`), the gates (`check_bk.m`, `check_bk_var.m`), `levels_ss.m`, and parameter provenance vs `data/pac_blocks/results_*.txt`.
**References:** `references/ecb-mc.pdf` (WP 3119), `references/ecb-re-base.pdf` (WP 2965), `references/FR-BDF-update.pdf` (BdF WP 1044, 2026), `references/wp736.pdf`.
**Method:** five parallel audit passes (2 paper-spec extractions + 3 model audits), all load-bearing findings independently re-verified line-by-line; the h_pac claims were verified by live regeneration under Dynare 7.0's own `pac.update.expectation` (frozen vectors reproduce ONLY under `lambda_i=0.1`, `psi_qm=0.0199`, max|diff| 4.9e-17).
**Out of scope (known/disclosed, not re-reported):** non-monetary VAR-dl IRF blow-ups (paper §7.5), full-MCE catastrophe (diagnostic-only), the gross-vs-net K/Y wedge in `levels_ss.m`, the 12 closed 2026-06-02 industry-split issues.

---

## Verdict

The model's **canonical alignment with the reference family is strong where it was deliberately engineered** (PAC algebra, kind='ll' stationary-gap idiom, E_{t−1}/h1 timing, PAC-coefficients-fixed-under-MCE policy, VAR-based term premium retained under MCE = exactly ECB-(RE)BASE p.7, clean MCE UIP jumper = WP 2965 Eq 10, s_gap re-spec values intact, mining ECM bit-matched to its golden). Parameter provenance is clean: 24/27 spot-checked live parameters bit-match the committed goldens; the 3 deviations (`psi_qm`, `psi_dw`, `alpha_ph_y` zeroed) are documented in-code (and sanctioned under the post-2026-06-07 coefficient policy, but two in-code comments still claim the old values — see L-list).

Three problem clusters are **HIGH**: (1) the frozen h_pac expectation vectors are no longer the expectations of the model they live in — three of five PAC blocks carry stale EC/AR speeds and **all five** carry tamed-belief rate weights applied to un-tamed live states, with in-code "BIT-IDENTICAL / invariant" comments that are mathematically impossible; (2) the 2026-06-09 fiscal I-O routing breaks the expenditure identity — effective demand weights sum to 0.787 and the implied G multiplier is ≈ +0.004, i.e. fiscal policy is inert by construction; (3) the verification infrastructure over-promises — the `check_bk_var` steady-state check reads a vector Dynare never populates (always passes), the "mean-reversion" predicate in both gates is a tautology (always passes), and the production REGIME-0 steady state contradicts the model's own drift equations (the retired Phase-0 residual gate's `max|resid|=5.83` was a **true positive**, not a broken gate).

---

## HIGH findings

### H1 — Frozen h_pac vectors are not the expectations of the production model

Per ECB-(RE)BASE (p.15) and Dynare's own `pac-tools/hVectors.m:42-56`, the h vector is a nonlinear function of the belief companion **and the PAC equation's own EC/AR parameters** (`a0`, `a_i`). It cannot be invariant to speed changes. Yet:

- **(a) Stale speeds in 3 of 5 blocks.** The aux generators carry pre-SA-fix speeds while production was re-estimated 2026-05-31:
  `aux/aux_consumption.mod:91` `b0_c=0.2661` vs `au_pac.mod:3230` `0.2307`;
  `aux/aux_housing_inv.mod:74-75` `b0_ih=0.4956, b1_ih=0.2934` vs `au_pac.mod:3241-3242` `0.5996, 0.3539`;
  `aux/aux_employment_nm.mod:84-87` vs `au_pac.mod:3246-3248` (b0_n 0.3145 vs 0.4798, etc.).
  Live regen quantification (production speeds, unchanged companion): dominant h entries move **+26% to +79%** (e.g. `h_pac_n_nm_var_n_hat_lag_1` 0.1698→0.3032; `h_pac_ih_var_ih_hat_lag_1` 0.2930→0.3877; `h_pac_c_var_c_hat_lag_1` 0.0748→0.0589). `pQ_nm` and `ib_nm` are in sync.
- **(b) λ_i-vintage mismatch in ALL 5 blocks + the PV literals.** The frozen h_pac and `pv_*` literals reproduce exactly (4.9e-17) only under the **tamed belief rate** `lambda_i=0.1` — but the h_pac projections read **live** states (`...*i_gap(-1)`, `au_pac.mod:1729`) whose law is `lambda_i=0.9576` (`au_pac.mod:1937`). The insulation design (`au_pac.mod:1645-1657`) routes only the `pv_*` objects through the shadow `b_*` companion; the PAC h terms are tamed weights × un-tamed realizations — the projection is not a conditional expectation under either companion.
- **(c) False provenance comments.** `au_pac.mod:896-897` and `:928-929` claim "h_pac vector BIT-IDENTICAL (max|diff|=0) — invariant to the b0/b1 SA-fix changes" (impossible per (a)); the re-verify date (05-30) predates the re-estimates it claims to cover (05-31). `aux_consumption.mod:72` says "b0_c=0.2307 kept" while line 91 sets 0.2661. `dynare/aux/build_pv_var.m:8` as checked in (λ_i=0.9576) does **not** reproduce the committed `pv_var_hvectors.txt` / production literals; re-running the committed pipeline would silently change production behaviour. The shadow companion has also drifted (`psi_qm` 0.0199→0 on 2026-06-09) from the weight-generating companion.

**Consequence:** in the shipped regimes the consumption, housing-investment and non-market-employment equations pair an EC/lag polynomial under one parameterization with an expectation term generated under another — each is "not a PAC" under any single parameter vector. The 2026-05-30 memory flag "h_pac not self-consistent after SA fix" is still true.
**Fix direction:** sync the 3 aux generators to production speeds, decide the λ_i question once (point h_pac at the shadow `b_*` states, or regen everything under live λ_i), regen all five h vectors + PV literals from the committed pipeline, re-run the gate, and delete the false comments. Until then, comments should say the truth: frozen vintage ≠ production parameters.

### H2 — Fiscal I-O routing breaks the expenditure identity; G is output-inert

The 2026-06-09 routing (`au_pac.mod:2666`) credits demand with only the market-input share of G: `(1−w_nm_g)·w_g·(dln_g−g_g)` = 0.114×0.24 = **0.0273**. But:

- The non-market sector receives **nothing**: `yhat_nmk_gap` (`:1932`) and `dln_y_star_nmk` (`:2076`) carry no G argument — the routed 88.6% "own-production" leg never reaches GDP. Effective expenditure weights sum to 0.55+0.13+0.06+0.0273+0.25−0.23 = **0.787 ≠ 1**.
- The import-demand indicator still debits **full** G: `w_iad_ne_g·(dln_g−g_g)` with `w_iad_ne_g=0.106` (`:1465`, `:2534`), passed 1:1 into `dln_m_ne` and subtracted at `w_m=0.23`. Net impact multiplier of 1pp G growth on the output gap ≈ +0.0273 − 0.0233 ≈ **+0.004**.
- Internal inconsistency: if 88.6% of G is own-production (~zero import content), an import content of 0.106 of *total* G implies ~93% of the residual market purchases are imported — not credible.
- `levels_ss.m:40-41` still hard-asserts the **full** identity `w_c+w_ib+w_ih+w_g+w_x−w_m=1`; the offline SS and the live demand identity now disagree about G/Y. The `sd_gap` diagnostic cannot catch this because `yhat_E` (`:2691`) is built from the same truncated `yhat_dom`.
- Reference check: in FR-BDF a +1%-of-GDP G shock yields an impact multiplier **> 1** (WP 1044 p.98); ECB-MC keeps full G in the GDP identity and runs fiscal exogenously. Neither drops own-production G from output.

**Fix direction:** route `w_nm_g·w_g·(dln_g−g_g)` into the non-market block (own-production raises non-market output one-for-one even at zero *gap* — e.g. into `ln_Q_nmk`/`dln_y_star_nmk`), and scale `w_iad_ne_g` to the market-input slice consistently with `w_nm_g`. Also stale: `:1932` comment still says "w_nm_g now unused".

### H3 — The gates verify less than they claim; REGIME-0 SS contradicts the model

- **Vacuous SS check:** `check_bk_var.m:19-22,87` reads `oo_.steady_state`, which the generated driver initializes to `zeros(264,1)` and `stoch_simul` never overwrites (the true SS is `oo_.dr.ys`, max|.|=5.85). `numel==n` passes, `maxss=0` always, `ss_ok` can never fail; the committed report's `max|steady_state| = 0.000e+00` is the zeros artifact. The Jacobian probe (`yy0 = repmat(ss,3,1)`) is likewise evaluated at the wrong point (benign only because the model is exactly linear).
- **Tautological reversion test:** `check_bk.m:45,61-62` (and `check_bk_var.m:45-47,90`): `yhat_end` is an element of the vector whose abs-max defines `yhat_peak`, so `abs(end) ≤ abs(peak)+1e-9` holds identically — a monotonically diverging IRF passes "mean-reverts". Only the magnitude bands bind, and they are loose: report shows peak −0.36% vs band 2.0 (5.5× headroom), s_gap −0.38% vs 5.0 (13×). The correctly-built early-window reversion test exists in the NONMON branch (`check_bk_var.m:76`) but `NONMON` defaults OFF (`:58`).
- **REGIME-0 SS contradiction:** unconditional equations force SS growth `g_y=0.75` (`dln_y_star_nmk = g_y + eps_y_nmk` `:2076`; `dln_g` `:2650`; `dln_m` `:2517`; `dln_y_star_*`), but the `@#if REGIME == 0` steady_state_model branch sets them to **0** (`:2984`, `:3002`, `:3103-3107`) — only `dln_x` was converted (`:2975`). A fresh REGIME-0 run accepts the zeros (verified from `oo_.dr.ys`), so the model is solved around a non-fixed-point; static residuals at the used SS are O(0.1–0.75) on live equations. **The Phase-0 "broken residual gate" (max|resid|=5.83) was correctly detecting this** and was dropped instead of the SS branch being fixed. IRFs survive only because the model is exactly linear; level reporting (`ln_QN_*`, `ln_G`, `dln_G_rep`, `report_levels`) and any moments run off a point that violates the model. Plus `options_.steadystate.nocheck=1` (`:3528-3530`) disables SS validation for every demote config including the shipped O2 hybrid, backstopped only by the weak IRF gate above. (`check_bk.m:23-28` also swallows the dynare exception into a dead variable — only `-batch` semantics save it.)
- Stale headline: the committed gate report's peak (−0.36%) shows the documented "yhat_au −1.40%" is pre-`alpha_c_r=0` vintage.

**Fix direction:** gates should read `oo_.dr.ys` and assert static residuals at it; reversion = `abs(end) < f·abs(peak)` with peak over an early window (copy the NONMON branch); convert the remaining REGIME-0 SS lines to `g_y` (as already done for `dln_x`); then the residual gate can be reinstated and `nocheck` scoped down.

---

## MED findings

- **M1 — UIP has no foreign-rate leg; `i_us` is dead.** `pv_i_uip` (`:2443/2445`) is the PV of the AU-only rate gap (both branches); `i_us` (`:2812`) appears on no RHS — `eps_i_us` moves nothing, a US tightening cannot depreciate the AUD. Both references carry the differential: ECB-(RE)BASE Eq 10 `i = i^F + E_tΔs` (foreign exogenous but present); FR-BDF uses PV sums of `i − i*` (WP 1044 eq. 94). Fix: PV of `(i_au−ibar) − (i_us−ibar_us)`.
- **M2 — Mining VA deflator is FX-blind.** `rho_pQm=0, alpha_pQm=1` (`:1419-1420`) ⇒ `pi_Q_m = dln_pcom` exactly (`:2094`) — USD commodity prices enter the AUD VA deflator with no exchange-rate term, while the import side correctly builds `p_oil_aud_level` (`:2231`). Live via `pQ_level` (w_pq_m=0.1166, `:1703`) → pi_c/pi_w. A world-price-taker AUD deflator is `dln_pcom + Δe_level`.
- **M3 — Commodity→CPI wiring FX-blind and sign-mixed, feeding the policy rule.** `pi_au_food`/`pi_au_energy` load USD `dln_pcom` (0.20/0.60, `:2780/2783`) with no FX term → headline `pi_au` → Taylor rule; meanwhile the direct petrol term in `pi_c` is `gamma_oil = −0.0147` (`:3275`) — wrong-signed (insig OLS written back verbatim) and stacked against the positive weights one level up. The belief Phillips keeps `+0.03·dln_pcom(−1)` (`:1688`) — beliefs and realizations disagree on the sign of commodity→inflation.
- **M4 — Fisher omission in the rate channels.** SR consumption uses nominal `i_gap(−1)` (`b2_c=−0.333`, `:1746`); the live capital-FOC `rKB_hat` uses nominal `i_gap(−1)` (`:1772`); `uc_k` (`:2354`) deducts only the *relative-price* term `(pi_ib−piQ)`, not expected inflation — a balanced inflation rise leaves uc_k unchanged. FR-BDF's SR consumption rate term is on the **real** Δrate (β₃=−1.07 on `Δr_LH−(Δī−Δπ̄)`, WP 1044 p.43) and all user costs deduct PV(π_Q). (ECB-MC has no direct rate term in consumption at all — `alpha_c_r=0` is ECB-aligned; the *remaining* nominal terms are the issue.)
- **M5 — Taylor principle violated.** `alpha_i=0.3001` (`:1031`): long-run inflation response 0.30 < 1 (impact 0.013 with λ=0.9576) — real rates *fall* when inflation rises; anchoring is carried entirely by the exogenous `pibar_au`. FR-BDF re-estimated α=1.04; ECB-MC's perceived rule responds to EA inflation with a stable VAR. AU-estimated value, but needs a deliberate sign-off (and is load-bearing for why VAR-regime inflation dynamics are anchor-driven).
- **M6 — `uc_k` unit mix.** `uc_k = wacc + delta_k − …` (`:2354`): wacc in %/q (SS 1.83) + δ as a *fraction*/q (0.0134) — depreciation enters ~100× too small (SS 1.85 vs ≈3.17). Dynamics largely insulated (investment reads diffs/gaps), but any level use inherits it; `levels_ss.m` mirrors the mix on one side (`:18-20`) and converts correctly on the other (`:72`).
- **M7 — tb_gap impact-sign inversion (reporting).** `tb_gap` (`:2475`) is built from `x_gap = ln_x_eq − ln_x_level` — target-minus-actual — so a depreciation *worsens* measured tb_gap on impact with zero actual trade change, and the artifact accumulates permanently into `nfa_gdp`. NFA paths under FX/world shocks are not interpretable as current accounts.
- **M8 — Belief-vs-realized divergence on the PAC targets themselves.** All four trending target laws load I(1) potential (`ln_QN*`) while their belief counterparts load stationary gaps or nothing (`a_c_y=0.419` live vs 0 in `aux_consumption.mod:79`; `ib_hat`/`n_hat`/`ih_hat` same class) — under VAR/O2 the expectation term misses the permanent-income/potential channel entirely. Partially disclosed (BELIEF_REGEN_FINDINGS: full regen BK-infeasible) but the disclosure covers `yhat_nm`, not the ln_QN-loading target laws.
- **M9 — Doc-vs-code drift on the commodity gap.** Docs/memory say "pcom_gap AR(0.92)"; the model has `rho_pcomgap=0.60` (`:1314`). The estimation layer (and the model's own pcom_gap regenerator in `results_mining_investment_ecm`) used 0.92. Whichever is intended, one of them is wrong; `dln_pcom` also carries a hardcoded `0.10*yhat_us` literal (`:2647`).

## LOW findings (abridged)

- `b3_x=−0.3610` (`:1201`): wrong-signed contemporaneous FX term in export growth (insig, verbatim) fighting the +0.4 LR elasticity.
- `delta_trad_s=−0.10` (`:3384`): tradables-CPI FX term sign is inverted under the model's own s-up=depreciation convention (reporting-only decomposition).
- `e_level` (`:2187`) maps real-TWI s_gap 1:1 into the nominal level; cyclical inflation differential omitted.
- Fiscal wealth satellite (reporting-only): procyclical transfers, `tau_G` has no receiving sector, `w_*` stocks decay 2%/q (not stock-flow consistent), no debt-feedback rule — vs FR-BDF's ρ_stab=0.1 transfer rules that are *required* for BGP asset convergence (WP 1044 p.74). Fine while reporting-only; a blocker if ever made live.
- PIM loading: `dln_k = (1−δ)dln_k(−1) + δ·(dln_ib−g_ib)` (`:2010` and siblings) — investment pass-through weight δ instead of BGP I/K = g+δ (dwellings ~2× understatement); `levels_ss.m:65` itself computes IK=g+δ, and `levels_ss.m:67` mixes `w_ih` into business-K closure.
- `w_iad_ne_*` sum to 1.073 (`:1462-1466`).
- Calibrated mining shock stds 1–2 orders below their estimated siblings (`eps_q_m` 0.03, `eps_ib_m` 0.08 vs eps_nmk 0.824) — variance decompositions will zero the mining block; the P3.7 #6 re-estimation never delivered the residual stds.
- Dead/stale: ~45 retired `h_pac_pQ/ib/n_*` params still declared; double assignments where the later silently wins (`b0_c` 823→3230, `b_PAC_c` 3276→3422, `alpha_pcom` 1074→1253) — the exact pattern that produced H1; stale comments (`psi_dw=0.0119` at `:1934` vs param 0; `w_ib_m=0.169` comments vs live 0.21; `kappa_10=0.97` ⇒ ~8.3y duration for a "10y" rate; `tp_ss=0.3` vs measured ~0.125).
- MCE recursions (REGIME=2 diagnostic only) use m=1 PV weights against deeper host lag polynomials — documented for consumption only, silent for the other four.

---

## Parameter provenance (spot-check, 27 live params)

24/27 bit-match the committed goldens (`rho_iv`, `psi_iv`, `n_q_m`=0.2414 accelerator vintage, `a3_nem`, `kappa_qk_m`, all five mining-ECM params, `rho_qm`, `delta_k_m`, `n_q_nmk`, `rho_nmk`, `delta_h`, `rho_pdw`, `b_ECM_pih`, `omega_pih`, `rho_ph`, `alpha_ph_r`, `lambda_ph`, `b_ph_ih`; `kappa_qh`/`rho_dw` at 3e-4 rounding). Deviations, all documented in-code: `psi_qm` 0.0199→0, `psi_dw` 0.0119→0 (P4.5 fallback), `alpha_ph_y` −0.1792→0 (BK exception). Shock stds for estimated blocks match goldens in pp units.

## Reference-alignment scorecard

| Dimension | Canon (paper) | AUSPAC | Verdict |
|---|---|---|---|
| PAC form & E_{t−1}/h1 timing | ECB-MC eq(1), 168 h1 terms, 0 leads | h_pac on lagged states, 0 leads in production | ✓ aligned |
| Growth neutrality | mandatory on trending targets (7×) | kind='ll' stationary gaps ⇒ not needed; housing demographic accel substitute | ✓ aligned (by design) |
| PAC coeffs fixed under MCE | both papers, explicit | same policy | ✓ |
| Term premium VAR-based under MCE | ECB-(RE)BASE p.7 | O2 keeps VAR pv_i | ✓ (sanctioned) |
| MCE UIP jumper | i = i^F + E_tΔs (Eq 10) | clean jumper, **but no i^F** | ✗ M1 |
| Consumption rate channel | ECB: none direct; FR-BDF: real-rate terms | alpha_c_r=0 ✓; residual SR terms nominal | ~ M4 |
| Taylor principle | FR-BDF α=1.04 | α=0.30 | ✗ M5 (estimated; sign-off needed) |
| Fiscal multiplier | FR-BDF impact >1; full G in identity | ≈0.004; identity sums 0.787 | ✗ H2 |
| Belief-VAR stability & consistency | "assuming the VAR is stable… converge" (ECB-MC p.56); h = f(companion, β, **a_k**) | companion stable; h stale vs a_k and λ_i vintage | ✗ H1 |
| Units | quarterly %; ×100//400 conversions explicit | uniform %/q, no 4x/100x mixing found in live equations (one δ-vs-% mix, M6) | ✓ mostly |

## Verified OK (coverage, abridged)

s_gap/UIP re-spec algebra and exact ratified values; mining-investment ECM bit-match; pcom accumulator algebra; additive-narrowing conformance (`/(1−w_ib_m)` etc. are decompositions, not renormalisations); eps_g = permanent expansion semantics; NFA reval sign; trade FX elasticities; GDP/VA/employment/import/composite weight sums (on the full-w_g basis); h_m=4/h_dw=1 in compiled lags; PV operator math (`(I−χΦ)^{-1}`, build_pv_var projection formula) at machine precision; MCE recursion = BDT m=1 form; discount set (0.95/0.98/0.97/0.92) internally consistent; `lambda_toti=0`/`psi_qm=0` confirmed dead; gates do fail-closed on unsolved/BK-count/eigenvalue/missing-IRF.

## Suggested remediation order

1. **H3 first** (it's the safety net): fix gates to read `oo_.dr.ys` + static residuals + windowed reversion; convert the remaining REGIME-0 SS lines to `g_y`; reinstate the residual gate; rescope `nocheck`.
2. **H1**: sync the 3 aux generators, settle the λ_i question, regen all h_pac + PV literals via the committed pipeline, gate, fix comments.
3. **H2**: route own-production G into the non-market block + rescale `w_iad_ne_g`; re-verify fiscal IRF vs FR-BDF's multiplier anchor.
4. M1/M2/M3 (FX wiring) as one "open-economy pricing" pass; then M4–M9 individually.
