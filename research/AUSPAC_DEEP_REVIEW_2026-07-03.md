# AUSPAC Deep Review — pre-RBA presentation audit

> **Implementation status (2026-07-03, branch `fix-deep-review-2026-07-03`):**
> **DONE** — C1 (s_bar/s_gap/e_level units; permanent ToT now a +0.66% LR boom, was −3.5% recession), M4 (external-block classes + check_bk gate scaling), M3 (consumption PAC growth-neutrality), M1 (DSR channel wired live, user-ratified), M2 (beta_u 0.644→64.4; beta_u_belief 2.73 impact-matched — naive ×100 and LR-matched values make the belief companion explosive; full h_pac+PV regen), nominal re-landing (alpha_s_pi 0.05→0.01 — the PPP leg drove an FX-CPI oscillation once ERPT went live; kappa_w restored to estimation-anchored 34.32, removing the M7.1 "calibrated-as-estimated" exposure), M7.6 (i_au cash/16 fix + guide). All three regime gates PASS after every step; IRF artifacts regenerated (backward + R1/R2 + nominal + regime CSVs).
> **ALSO DONE (later 2026-07-03):** C2 — root cause found (dataset deletion + gap-method rebuild; load_abs_csv_col→model-data redirect followed by model-data regeneration; Jul-2 .mat rebuilds). Four-file historical vintage pinned (`data/*_estimation_vintage.csv`) and archaeology verified (consumption/employment/va_price reproduce old values EXACTLY); five core blocks re-transcribed to the current reproducible chain (b0_c=0.2006, b0_n=0.5034/b1_n=0.2391, b0_ih=0.2974/b1_ih=0.0609, b0_x=0.3749/b1_x=0.0979, b0_pQ=0.2577/b1_pQ=0.3037); `data/check_estimation_vintage.m` verifies all nine tracked coefficients EXACT in 'current' mode; aux/h_pac/PV regen + gates ×3 PASS. C3 — §5.4 rewritten on the AENA truth (indexation story retracted), κ_w provenance history completed, Taylor/FX/DSR/speed tables updated, §1.4 revision note added, reverse-split into paper_sections (19 files), PDF rebuilt.
> **REMAINING** — M5 (belief fiscal-blindness table), M6 residuals (consumption IRF decomposition, Okun u-gap persistence), M7.2–.5 (HAC columns, COVID robustness), M8 (eps_nt long IRF), Tier-3 sweep, forecast-evaluation section, full prose IRF re-pin (repin_run.sh) once the fix branch is ratified.

**Date:** 2026-07-03
**Method:** Eight parallel specialist review streams (demand equations; supply/sectoral; nominal/financial/policy; coefficients; IRF properties; expectations/solution architecture; scope gaps vs reference models incl. paper-vs-code audit; data/estimation integrity), followed by independent hand-verification of every CRITICAL/headline claim against `dynare/au_pac.mod`. Reference models consulted: FR-BDF (wp736 + update), ECB-BASE / ECB-MC / ECB-(RE)BASE, RBA MARTIN & DSGE-AUS, Treasury peer AU models.
**Verification key:** ✅V = hand-verified in code by the reviewer; ✅×N = independently found by N separate review streams.

---

## Executive verdict

The model is **substantially sound and presentable** — the architecture (PAC + belief-VAR three-regime design, five-way sectoral split with gap-as-residual closure, commodity trend/cycle re-architecture) is coherent, the adding-up identities are machine-exact, ECM signs/loadings are uniformly corrective, the BK/saddle structure is fully explainable analytically, and the monetary/fiscal/transitory-commodity IRFs are defensible against MARTIN/FR-BDF benchmarks.

However, the review found **3 must-fix items** before any external showing:

1. a genuine **units bug that breaks the permanent terms-of-trade IRF** (the single most Australian experiment in the model),
2. **non-reproducibility of the core estimated coefficients** from the repository as it stands, and
3. a **stale wage-Phillips block in the working paper** whose institutional story (near-full CPI indexation) is the *opposite* of the live model (zero indexation).

Below these sit a tier of MAJOR issues that are individually defensible but need either a quick fix or a prepared answer: the flagship DSR mortgage cash-flow channel is wired to a reporting-only object (zero IRF contribution); the live Taylor rule's activity leg is ~100× weaker than intended (percent/fraction seam, three streams found it independently); the consumption PAC misses the growth-neutrality fix applied to every other PAC; and the external-accounts block mixes unit classes and is (weakly) live.

---

## TIER 1 — CRITICAL: fix before anyone sees the model

### C1. Permanent-ToT IRF broken: `s_bar` (percent-class) summed with `s_gap` (fraction-class) — 100× RER overstatement ✅V

- **Where:** `s_bar = -theta_rer_com*pcom_bar` (au_pac.mod:2070) enters `(s_bar + s_gap)` in `ln_x_eq` (:2697), `ln_m_ne_eq` (:2738), `ln_m_e_eq` (:2758), `e_level` (:2390), `de_level` (:2395).
- **Units chain (verified):** `pcom_level` accumulates `dln_pcom` (percent-class; `eps_pcom` stderr 6.4933 "percent"), `pcom_bar` must share that class (`pcom_gap = pcom_level − pcom_bar`), so `s_bar` is percent-class. `s_gap` is fraction-class (`eps_s` stderr 0.03 "fraction class"). The trade level targets are fraction-class logs.
- **Observed damage (report_nominal_eps_tot_perm.csv, all 3 regimes):** +10% permanent ToT → real exports **−40%** (γ_x·1.07 = 0.428 log — exact fingerprint), imports **+27% permanently**, GDP trough **−3.5%**, permanent trade deficit ≈ **12% of GDP**. History says a permanent mining boom raises GDP; the model currently says it causes a recession.
- **Note the seam cuts both ways:** inside `e_level` (which feeds `pi_Q_m` alongside percent-class `dln_pcom`), the `s_gap` leg is 100× *under*-weighted, so transitory FX→mining-deflator pass-through via `e_level` is near-zero.
- **Also symptomatic:** `eps_tot_perm` stderr 0.05 — in percent class that is a 0.05% permanent shock (comment implies "small permanent shift" was intended as ~5%); the block's units intent needs one consistent decision.
- **Fix:** divide `s_bar` by 100 at every seam where it meets fraction-class objects (or define `theta_rer_com = 0.00107` against percent `pcom_bar`), decide the `e_level` class explicitly, regen `report_nl_*`/`report_nominal_*`, re-verify the +0.7% LR GDP gain and s_gap stationarity (s_gap currently ends +3.3% permanently displaced in forward regimes — likely entangled with this bug).

### C2. Core estimated coefficients are not reproducible from the repo (data/estimation stream)

- The estimation input `dataset.csv` is **gitignored**; the original vintage was deleted (recoverable only via `git show 7995ce7^:dataset.csv`); the committed rebuilder `build_dataset.m` uses a *different output-gap method* and says so ("for RE-ESTIMATION the gap-method change shifts coefficients").
- Re-running the estimators today produces **different numbers than the .mod**: `b0_c` 0.1816→0.2006, `b0_n/b1_n` 0.4798/0.2506→0.5034/0.2391, `b0_ih/b1_ih` 0.3165/0.0684→0.2974/0.0609, `b0_x/b1_x` 0.3632/0.0923→0.3749/0.0979.
- Core `results_*.txt` are untracked (blanket `*.txt` gitignore), so no committed artifact pins what the .mod values were estimated on.
- `check_calibration_sync.m` structurally cannot catch this: only 39/85 estimators have snapshots — **none of the five core PAC blocks, either Phillips curve, or the trade blocks** — and it never compares snapshot→.mod (one live drift instance found: house-price block snapshot ≠ .mod values, with a stale "wired REPORT-ONLY" note on a block that is actually live).
- **Fix:** either (a) commit the exact estimation vintage (`dataset_estimation_vintage.csv`) + force-add core results files, documenting per-parameter vintages, or (b) re-estimate everything on the current reproducible dataset and re-transcribe (accepting IRF re-verification). Then add `.matport.txt` producers-of-record for the ~10 core blocks and a Tier-2 grep check of .mod assignments vs snapshots.

### C3. Working paper's wage-Phillips block is stale — and its institutional story is reversed (paper-vs-code stream; 21 spot-checks)

- Paper says: κ_w=24.5, λ_w=0.0872, **γ_w=0.8628 with a "Australian wages are near-fully CPI-indexed / Fair Work" narrative**, WPI data (N=121), ε_w=0.1397. Live code (post 2026-06-30 AENA switch, commit 061fcb7): **κ_w=17.0, λ_w=0.356, γ_w=0.0 (zero CPI indexation, anchored to pibar), AENA per employee (126 obs), ε_w=0.72** (5× shock std).
- Affected paper locations: §5.4 + Table 5.2 (whole section), §3.5 recap (866–894), §1.4 κ_w provenance narrative, Table 2.4 row, §5.4's "−0.30 %/q annualised" claim (internally inconsistent with its own Table 2.3), Appendix B ε_w row, Appendix E rows 7223–7224, Appendix F 7450–7476.
- Everything else spot-checked **matches** (Taylor/B1, Fix-C, F2 shares, commodity re-arch, consumption Table 6.2, FX Table 11.2, exports, fiscal, CPI composition, business investment, κ_debt collision story).
- **Fix:** rewrite the wage sections around the AENA estimation; re-pin wage-dependent IRF figures from a fresh compile (headline CPI −0.047 %/q likely survives — κ_w=17 was calibrated to preserve it).

---

## TIER 2 — MAJOR: fix or prepare an explicit defence

### M1. Flagship DSR / mortgage cash-flow channel is inert ✅×2 ✅V

`DSR_gap`/`dep_inc_gap` feed only `dln_c_star_bar → ln_C_star → ln_C` — a **reporting-only** trend chain. Live consumption (`ln_c_level` :1808, `c_hat` :1819) contains no DSR/deposit terms; `alpha_c_r = 0` kills the only other entry. Yet the paper calls the DSR channel one of "the two live routes by which the housing/credit block reaches GDP", uses it to justify excluding i_LH from the house-price law, and calls it "best-in-class among the comparators" — while §6.3 (correctly) says the opposite. Mod comments ":1740/:3081 i_dep load-bearing" are false. **The mortgage cash-flow channel is THE canonical RBA household transmission mechanism** — its IRF contribution is currently exactly zero. Either wire `alpha_DSR·ΔDSR_gap/100` into `diff(ln_c_level)` (stationary, BK-safe, right-signed estimate exists) or rewrite every paper passage that calls it live.

### M2. Live Taylor rule's activity leg is effectively nil (percent/fraction seam) ✅×3 ✅V

`beta_u=0.644` multiplies fraction-class `u_gap` inside a percent-class rule: LR response ≈ **0.0064 %/q per 1pp unemployment gap (~2.6bp annual) — ~78× weaker than MARTIN's ≈2pp**. Inherited from the same seam in the legacy `beta_i=0.0837` output-gap leg (the B1 impact-matching preserved the mis-scale). The repo already knows: `research/MODEL_HISTORY_AND_FINDINGS.md:715` ("effective output response ~nil") and the shocks doctrine (:3800–3804) — κ_w was rescaled for exactly this seam; β_u never was. Consequences: the live rule is inflation-only in practice (and α_i=0.30 < 1, so nominal anchoring rests on `pibar_au`); **every non-monetary scenario embeds ~zero endogenous policy lean against activity**, overstating fiscal/commodity/demand multipliers vs a MARTIN-style rule. The belief rule has the same scale (internally consistent, equally activity-blind). Decide explicitly: rescale (β_u≈64 per fraction unit, or MARTIN's 2-per-pp) with h-vector/PV regen + gate re-verification, or document the near-nil activity leg as a deliberate estimated-AU feature in §13.

### M3. Consumption PAC is not growth-neutral (REGIME 0/2) ✅V

The frozen h-vector loads `+0.0393·c_hat(−1)` (:943, :1801). At the post-shock steady state after any permanent supply shift (TFP, population, NAIRU, ToT): `0 = 0.1816·(c_hat − ln_c_level) + 0.0393·c_hat` ⇒ `ln_c_level = 1.216·c_hat` — a **~+22%-of-shock permanent consumption overshoot**, violating the imposed unit permanent-income elasticity. This is exactly the disease already diagnosed and fixed for the ib (:1900–1904), ih (:1842–45) and mining (:2087) PACs; consumption is the one PAC that missed the fix. MCE regime is immune (recursion loads Δc_hat→0) — so VAR-vs-MCE long-run comparisons differ for a spurious reason. Fix with the same analytic growth-neutral form (κ_pac_c on the persistent leg) or mining-style cyclical-proxy loading; bit-identical for stationary shocks.

### M4. External block (`tb_gap`/`nfa_gdp`/`ca_gap`) mixes unit classes — and is live via `alpha_s_nfa` ✅×3

`tb_gap` (:2668) adds fraction-class volume gaps to percent-class `pcom_gap`; `nfa_gdp` (:2675) adds percent-class `inc_out_gap` to fraction-class reval; the neighbouring `gni_gap` (:2682) does the ×100 conversion correctly, proving the intended pattern. Volume legs are ~100× underweighted. Contrary to code comments and paper §10.3 ("report-only, feeds nothing live"), `s_gap` reads `−alpha_s_nfa·nfa_gdp(−1)` (:2634) — the mis-scaled stock feeds the live exchange rate. Any published external-position chart under a commodity shock will show volume responses ~100× too small. Fix: one class for the whole chain (×100 volume/reval legs), re-check commodity IRF s_gap/nfa moments, reconcile the report-only claims.

### M5. Belief system: undisclosed hawkishness gap + fiscal blindness (expectations stream)

(a) The belief policy rule (:1764) applies loadings **without** the (1−a1_i) normalization: implied LR responses ≈2.0 (inflation) and ≈5.1 (u-gap) vs live 0.30/0.644 — beliefs expect a ~7× more hawkish policy than the live rule delivers, and those beliefs price `pv_i`, `pv_i_uip`, `pv_u_gap` in ALL regimes. (b) The belief companion receives only {eps_q*, eps_i, eps_pi} — **fiscal (eps_g), consumption, housing, FX shocks never update beliefs**: under REGIME=0 a fiscal expansion produces no expected-policy repricing of the 10-year rate and no wage-slack response, while the PAC h-vectors *do* read live states (dual information structure). (c) The belief-Phillips slope is wrong-signed (κ_pi_belief=−0.0336: booms lower expected inflation). (d) The belief wage proxy predates the AENA switch and the sync guard's Tier 1 doesn't cover wage rows — regen due. Add a "which shocks update beliefs" table to §3.1; quantify the belief-vs-live rule gap; re-run `check_belief_sync` + Tier-3 regen.

### M6. IRF-level concerns needing a prepared answer (IRF stream)

- **Unemployment decays 4–5× faster than the output gap** (u +0.165pp @Q4 → +0.016 @Q12 while yhat still −0.31): Okun dynamic inconsistency; policy feedback (which reads u_gap) dies unrealistically early. RBA reviewers will difference these immediately.
- **Consumption trough −1.9% per 100bp ≈ 2× MARTIN** (was −0.365% in June 13 audit; the wealth/leverage/perm-income merges tripled it). Headline GDP looks moderate partly because production-side GDP damps a large demand response (ln_Q −0.40 vs ln_Q_E −0.58). Decompose C into wealth/leverage/perm-income/rate legs; decide which GDP is the headline.
- **Full-MCE shows essentially zero inflation response to policy** (pi_c −0.025pp vs VAR −0.13): "rational expectations kill monetary transmission" is a hard sell and flips the usual sign of the forward-Phillips result. Present VAR+HYBRID; explain or fix MCE.
- **VAR-regime 10-year rate barely responds/wrong sign** after a hike (+0.0008 then −0.036) — documented Fix-C property; show HYBRID i_10y in the deck.
- Positives to cite: LR neutrality to Q200 all regimes; no ringing; monetary GDP −0.40/−0.52% with matching timing (between RBA DSGE and MARTIN — the old "half MARTIN" concern has eased); fiscal multiplier 0.72; sensible transitory-commodity Dutch-disease pattern; permanent-FX pass-through sane; model beats RW/AR(1) 1-step OOS for pi_au and yhat_au.

### M7. Estimation-method exposures (data stream — the five things a referee will punch)

1. **κ_w=17 is an IRF-target calibration** (OLS slope 0.32; PV-rescale arithmetic exists in `estimate_wage_phillips_pv.m`) presented in an estimated block; unconstrained λ_w is negative. Present as calibration-within-estimation-bounds with the scale arithmetic shown.
2. **b2_c=−0.71 originates as an accidental ×100** of the −0.0071 estimate, kept for proximity to FR-BDF's −1.07, and applied to a different regressor than estimated. Reframe as deliberate FR-BDF-anchored calibration (identification genuinely fails — MARTIN has the same problem).
3. **The business-investment PAC is FR-BDF's French calibration verbatim** (b0–b3 = wp1044 table values) after AU data robustly rejected the PAC restriction. "Australia's investment dynamics are France's" is the single most attackable sentence — consider re-anchoring to MARTIN dynamics or pre-empt explicitly.
4. **Trade elasticities imposed/calibrated with wrong-signed AU estimates; export EC speed partly selected on IRF shape; no COVID dummies in trade/wage regressions** (consumption/investment/employment have them — inconsistent treatment). Run 1993–2019 robustness columns.
5. **No HAC anywhere; classical SEs on generated regressors** (HP-1600 gaps, first-stage PV terms); clamps bind (b1_c=0.01 boundary, raw negative). Add Newey-West to `ols_full.m` (trivial), re-report key t-stats, relabel clamped params as calibrated.
6. **Bonus (fix now):** `prepare_estimation_data.m:61` divides the already-quarterly cash-rate column by 4 again (cash/16) — flagged in the guide ("Gotcha A" section referenced but missing), unfixed.

### M8. Natural-rate violation for permanent sector-employment trends (supply stream)

`nmk_trend` (care-economy, :2161) cumulates into permanent non-market employment, but `dln_n_star_bar` (:2482) has no matching labour-supply leg ⇒ **u_gap shifts ≈ −0.43pp permanently per 1σ eps_nt** and never returns to NAIRU (feeds live Taylor rule, c_hat, ih_hat permanently). Verify with a long eps_nt IRF; if unintended, add permanent sector-employment components to `dln_n_star_bar` or route via participation.

---

## TIER 3 — MINOR / hygiene (sweep before circulating)

1. **pQ composite weights sum to 0.9965** — no agriculture price slice; `piQ_dom` denominator (1−w_pq_m)=0.8834 vs actual non-mining mass 0.8799 (:1785, :1366–1430). Renormalise.
2. **Non-market I-O closure wedge:** wired Σw_i·n_i = 0.1718 ≠ comment's 0.1945 ≠ target w_qn_nmk = 0.1849; not covered by `check_identities.m` (market closure is). Fix comment, add check.
3. **Import-content weights `w_iad_ne_*` sum to 1.073** (+ energy 0.058 ⇒ 1.131): with β_m_ne=1 a balanced 1% demand expansion raises the LR import target 1.073%. Verify against ABS I-O source (:1444–48).
4. **Dead-parameter cull (~25):** entire legacy CPI-Phillips block (λ_pi, κ_pi, α_pc, ρ_pc… — comments present them as live), b0–b3_m, w_iad_c/ib/ih/g/x, β_px, α_pcom, β_i_belief/λ_i_belief, β_s_perm, six stale `pv_*_aux` states compiled in every regime, `dln_G_rep ≡ dln_g`, `g_hat` unconsumed, `pv_r_lh_gap` computed-but-dead in all regimes (α_c_r=0) yet described as an active jumper.
5. **Wrong-signed insignificants kept live** (α_pib=−0.0861, α_px=−0.0333, β_pih_m=−0.0194, b2_pQ=−0.076, κ_pi_belief=−0.0336) while γ_oil was zeroed for the same offence — adopt one rule and disclose.
6. **Near-dead EC speeds silence claimed cointegrations:** b_ECM_pih=0.008 (86q half-life), theta_rer=0.0067 (103q). Ensure the paper doesn't claim these as operative.
7. **Stale-comment sweep** (reviewers read comments as spec): ":2109 dln_lambdaN moved out" (it's inside), ":195/2883 yhat_nonfarm LIVE" (report-only), ":1402 iv_gap pp" (fraction), ":2519 lfp_gap report-only" (live at phi_lfp=0.5 — reverses the truth), ":1740/3081 i_dep load-bearing" (false), ":1219 NFA report-only" (live via α_s_nfa), ":2973 financing block report-only" (live via sovereign premium → i_10y), ":1956 exogenous pibar_au" (semi-endogenous), aux "λ_i=0.1 belief vintage" comments (retired), `check_bk.m` stale n_exp/root comments.
8. **Fiscal solvency is imposed, not emergent:** `w_G = 0.98·w_G(−1) + 0.02·w_G_ss + b_G` hard-codes reversion (r−g ≈ −2%/q implicit); interest priced on SS stock only (no snowball); the debt-stabilising transfer rule is belt-and-braces on an already-stable stock — and the block IS live via `cp_gap → i_10y`. Replace with the linearised debt identity and let κ_debt_fiscal genuinely stabilise.
9. **`p_C_star` LR basket omits the public-price slice** the SR pi_c composite includes (weight ~0.119 vs 0) — persistent public-wage relative-price moves get error-corrected back out of the CPI level (:1972 vs :2800).
10. **Real-rate deflator conventions heterogeneous:** 10y nominal deflated by 1q realized inflation (jumpy under GST-type shocks); US side of the s_gap real-differential leg uses trend-only rates while AU side is cyclical. Footnote or harmonise.
11. **`ln_ib_level` blends a trending var into a stationary composite** — benign only because the BGP test is disabled (`balanced_growth_test_tol=1e6`); write it on `ln_ib_m_cyc` (bit-identical, self-documenting). Keep a CI job running the BGP test with whitelisted false-positives.
12. **IRF artifact staleness + CSV writer:** report_nl_*/report_nominal_* predate the AENA merge (nominal block ~60% too steep); audit_monetary_report.txt (Jun 13) fully stale; saved_irfs_var.mat predates commodity re-arch; `gen_monetary_irf_csv.m` ×100-scales already-pp share_* columns (deck-chart trap). Regen all post-fixes.
13. **Gates:** VAR gate doesn't assert the unit-root count; NONMON=1 off by default — pin the count, run NONMON in a pre-release CI pass. HYBRID eig band hardcoded to the current 1/β_uip — derive from parameters. OPS=1 unguarded against REGIME≠0 — add `@#error`.
14. **94 duplicate-symbol preprocessor warnings** per compile mask new collisions (the κ_debt class already bit once) — dedupe or whitelist-diff in CI.
15. **Data provenance:** 5/6 financial intermediate CSVs not byte-reproducible (CGS-10y missing, splices unpinned); pre-2003 house-price history UNVERIFIED (pin the Stapledon citation — RBA will recognise the series); PROVENANCE_GAPS.md still references deleted .py builders; `FORECASTING_DATA_UPDATE_GUIDE` + `prepare_estimation_data.m` headers still describe synthetic-ULC/WPI wage source.
16. **Chain-volume components subtracted linearly** in market-capital builder (standard practice, undocumented) — one-line caveat.
17. **Export split drift chimera:** `dln_x_res` SS=0 but `dln_x_nonres` SS = g_x/(1−w_x_res) ≈ 6.3% p.a. — reported observables not interpretable as sub-aggregate growth. Label or re-drift.
18. **Consumption timing questions** (verify intent): `alpha_wtH_u=+0.30` makes unemployment *raise* the household labour-income gap (transfer double-count with `alpha_tr_u=+0.30`, or sign flip?); net contemporaneous output-gap loading in the consumption PAC is −0.39 (HtM differentials net against contemporaneous yhat while income gaps respond with a lag).
19. **σ_ces stale vs regenerated calibration** (0.5366 vs 0.5178) — but aggregate-CES params are dead; mark legacy in the paper or refresh. `i_ss=1.0491 %/q ≈ 4.2% p.a.` labelled "≈ RBA neutral" — RBA estimates are ~3–3.5%; label as sample-mean.
20. **Forward-branch `s_gap` is a different equation, not just a different expectation** (drops ρ_s AND β_s_tot): regime FX comparisons conflate re-specification with forwardness; the commodity-currency leg exists in one regime out of three. Document or carry the terms across (also: eps_tau_CIT lin-vs-nl validation flag — eyeball once).

---

## What is verifiably solid (cite these)

- **Identities:** five-way GVA weights Σ=1.0000 exactly; employment shares Σ=1.0 exactly; mining time-to-build Σ=1.000000; GDP=ΣVA+inventories and gap aggregation machine-verified <1e-8 (`check_identities.m`); expenditure weights close exactly; static SS residual 4.44e-16 in all three regimes.
- **Dynamics:** every ECM error-corrects with the right sign; growth-neutral PAC algebra for ib/ih verified exact; trade target trend-homogeneity exact; no I(1)-into-stationary-gap instances anywhere (the historical bug class is fully purged); inventories stock/flow consistent with zero permanent GDP effect; population/NAIRU netting shows no double-counts.
- **Solution:** BK roots fully explainable (5 PV roots at 1/discount + 6 PAC roots; the "1.087 tight saddle" is just 1/β_uip); regime gating complete — no equation bypasses a PV/PAC switch; PV literals byte-reproduce from the companion generator (max|Δ|=0); m=1 MCE-PAC recursion re-derived and exact.
- **Nominal block:** SS constants exactly consistent across every rate equation; s_gap sign conventions coherent across all eight legs; import-price pass-through chain SS-exact; nominal P×Q hub class bridges correct; tax wedges (GST/PAYG/CIT) present and right-signed.
- **Transcription:** where snapshots exist, .mod matches to 4dp (6/6 outside housing); paper matches code on 14/21 deep spot-checks (all mismatches = one stale wage block).
- **IRFs:** monetary now −0.40/−0.52% (VAR/HYBRID) with MARTIN-consistent timing and inflation in the MARTIN band; LR neutrality to Q200; no oscillation pathologies; OOS beats RW/AR(1) 1-step on inflation and the gap.

---

## Scope gaps vs reference models (ranked for an RBA audience)

| Gap | Who has it | RBA salience | Effort | Comment |
|---|---|---|---|---|
| **Forecast evaluation / fan charts in the paper** | ECB-BASE (RMSE vs BVAR + bootstrap fans), DSGE-AUS (OOS RMSE 1–10Q), PEER-B (Budget use) | **HIGH — likely first question after IRFs** | Medium | Harness EXISTS (`forecast_backtest.m`, `forecast_density.m`, 3-mode); `results_forecast_eval.txt` has only 1-step pseudo-OOS for 2 equations (pi_au beats RW/AR 0.745 vs 0.784/0.919; yhat_au ~ties AR). Paper: zero content. Run the multi-horizon full-model backtest + density fans and add a section — the single highest-value pre-seminar addition |
| Live mortgage cash-flow/DSR channel | (AUSPAC *claims* it; MARTIN has it live) | **HIGH** | Hours | = M1: wire it or reword |
| Household income decomposition (behavioural, taxed) | FR-BDF ★, ECB-BASE ★, PEER-B partial | MED-HIGH | Weeks | AUSPAC has 3 income gaps + PAYG — thinner than FR-BDF §4.10 accounting |
| Fiscal detail (tax bases, stabilisers as revenue elasticities) | FR-BDF ★, PEER-B ★ (5 tax types), PEER-A ★ | MED-HIGH | Weeks | AUSPAC has 3 rate gaps + rule; PEER-B's tax-type detail is Treasury's benchmark |
| Labour-market detail (vacancies, flows, underemployment) | PEER-A ★ (vacancies, duration), others thin | MED | Months | Everyone but PEER-A is thin; AUSPAC has participation+hours already |
| Bank lending block (6 rates, spreads on gaps) | ECB-BASE ★ | MED | Weeks | AUSPAC has mortgage/BBB/blended WACC — partial coverage already |
| Survey-anchored expectations | ECB-BASE ★ (SPF anchor) | MED | Weeks | pibar_au is model-generated; RBA has survey/market measures to anchor to |
| Housing supply / rental market | PEER-A ★ (vacancy, rents), PEER-B partial | MED | Months | AUSPAC dwellings quasi-industry is demand-side |
| LNG/iron-ore/coal disaggregation | Nobody (all single-commodity) | LOW-MED | Months | AUSPAC's single pcom matches all peers; note `data/abs_6457_epi_ores_coal.csv` already in repo — 2–3 price leaves feeding the pcom composite is feasible without touching the trend architecture |
| Migration/population endogeneity | Nobody | LOW-MED | Months | All peers exogenous; but AU migration policy salience is high |
| Inventories | PEER-B ★, PEER-A ★; FR-BDF/ECB none | LOW (have it) | — | AUSPAC HAS a stock-EC inventories block — ahead of FR-BDF/ECB here |
| Superannuation wealth | Nobody | LOW-MED | Months | AU-specific: a super leg in financial wealth would be a genuine differentiator |
| Climate/energy transition | Nobody | LOW | — | No peer has it; park |
| Income distribution / HtM detail | ECB-BASE partial (2 types) | LOW | — | AUSPAC's 3 HtM legs ≈ peer standard |
| Kalman/measurement layer + fan charts | ECB-BASE ★, DSGE-AUS ★ | MED | Weeks | OPS=1 smoother exists; fan-chart/forecast-eval evidence thin in paper |
| Multi-region foreign block (China) | Nobody (ECB-MC intra-EA only) | LOW | — | Not a gap — a **strength to advertise**: AUSPAC's China IP leaf (t=3.2, :1131–1134) beats peer AU models/MARTIN's aggregate-MTP treatment |

**Net position:** AUSPAC's coverage is at or above the semi-structural peer frontier in sectoral supply detail, commodity architecture, housing/credit wealth channels, and inventories; below FR-BDF/ECB-BASE on household income accounting, fiscal tax detail, and survey anchoring; below PEER-A on labour-market and rental detail. No missing block is disqualifying for a first presentation.

---

## The questions your discussants will ask (with honest answers)

1. **"Your Taylor rule responds to inflation with 0.3 and to unemployment with effectively zero — how is this a policy model?"** — Currently the weakest point (M2). Fix or own it before this is asked.
2. **"Show me the permanent ToT experiment."** — Broken (C1). Must be fixed; after the fix the muted-commodity story (§12's four mechanisms) is genuinely strong and well-documented.
3. **"Can you reproduce your coefficients?"** — Currently no (C2). This must be yes before circulating code.
4. **"Your wage equation says indexation is zero but your paper says near-full — which is it?"** — C3. Zero (AENA re-estimation); rewrite §5.4.
5. **"How does a rate rise hit indebted households?"** — Housing user-cost and wealth, NOT cash-flow (M1). Wire DSR or answer honestly.
6. **"Why is your consumption response twice MARTIN's?"** — Needs the leg decomposition (M6); may need re-scaling of wealth/leverage interactions.
7. **"Why does full-MCE kill inflation transmission?"** — Present VAR+HYBRID as production/scenario pair; explain the anchored-pibar + PV-wage mechanics or fix.
8. **"What's France doing in your investment equation?"** — M7.3. Pre-empt with the AU rejection evidence and a sensitivity fan.
9. **"COVID treatment?"** — Inconsistent across equations (M7.4); run pre-2020 robustness columns; no parameter-stability analysis exists.
10. **"Why should we believe OLS t-stats on HP-filtered gaps?"** — Add Newey-West columns (a day's work) before the seminar.
11. **"Show me forecast performance — RMSEs vs AR/BVAR benchmarks."** — Currently the weakest answerable question: only 1-step pseudo-OOS for two equations exists in `results_forecast_eval.txt`, nothing in the paper — while ECB-BASE and DSGE-AUS both publish full OOS evidence. The harness exists; run it. Highest-value fix per effort.
12. **"Why three regimes, which do you stand behind, and why does your MCE amplify when FR-BDF's damps?"** — Genuinely GOOD answer available (VAR=production byte-identical; HYBRID deepest at −0.52%; FR-BDF divergence traced to consumption error-correcting to output not forward income; all gates pass) — with one required caveat to volunteer first: the real-side MCE comparison is effectively one live PV (`pv_u_gap`), since `pv_yh` and `pv_r_lh_gap` are wired dead, so "full-MCE ≈ HYBRID" is partly mechanical.
13. **"Can this model do fiscal scenarios?"** — Multiplier story is coherent (impact ~0.39, peak ~0.7, a deliberate rebuild from an indefensible 1.49), stabilisers/tax gaps right-signed — but disclose that solvency is imposed by the 0.98 device (Tier-3 #8), interest is priced on the SS stock only, and beliefs never see fiscal shocks (M5b). Expect sharper pushback if Treasury is in the room.

---

## Suggested execution order

**Week 1 (blockers):** C1 s_bar/100 fix + IRF regen → C3 wage-section rewrite + wage IRF re-pin → C2 estimation-vintage pinning → M1 DSR decision (wire or reword) → M2 Taylor-leg decision (rescale or document) → M4 tb_gap/nfa class fix.
**Week 2 (defence prep):** M3 consumption growth-neutrality fix; M6 consumption-IRF decomposition; M5 belief-sync regen + "which shocks update beliefs" table; M7 Newey-West + COVID robustness columns; M8 eps_nt long IRF check; **run the multi-horizon forecast backtest and write the forecast-evaluation section** (highest value-per-effort item for an RBA audience).
**Before circulation:** Tier-3 sweep (stale comments, dead params, artifact regen, provenance pins).

*Generated by an eight-stream parallel review with independent verification; findings marked ✅V were hand-checked against the code by the coordinating reviewer.*
