# AUSPAC PAPER — GROUND-TRUTH MANIFEST (2026-06-28)

Canonical re-pinned numbers for the full ground-up paper rewrite. EVERY number here is from a
fresh compile of `dynare/au_pac.mod` at **HEAD `9b62a53`** (2026-06-28), via the committed gate /
probe scripts re-run this session (`repin_run.sh`). **Never invent a number.** If a paper number
cannot be re-pinned from this file or the live model, KEEP the existing value (no visible TODO).

Source-of-truth model: `dynare/au_pac.mod`. Pipeline: `.md` -> pandoc -> `.tex` -> tectonic -> `.pdf`.
Supersedes `paper_GROUND_TRUTH_2026-06-19.md` (which was pre the ~30 commits of 2026-06-23..06-28:
housing wealth/debt/leverage/turnover, OTC/stamp-duty, Tobin-Q capital accelerator, agriculture,
demand-determined non-market, population/NAIRU/participation/hours labour supply, TFP->GDP 1:1,
Taylor-on-u-gap, kappa_w slope-on-PV, commodity trend/cycle P1-P3, permanent-FX RER Dutch disease).

Re-pin scripts (all re-run 2026-06-28): `check_bk_var` (R0), `check_bk` (R2/R1), `regen_all_artifacts`,
`extract_regime_irfs` x3, `probe_shocks` (R0/R2), `probe_pop`, `diag_supply_shocks`, `permanent_fx_irf`,
`repin_supp`. Reports under `dynare/repin_log_*.txt`, `dynare/*_report.txt`, `dynare/regime_irf_*.csv`,
`dynare/repin_supp_report.txt`.

---

## A. DIMENSIONS & BLANCHARD–KAHN (3 regimes)

| Quantity | Value | Source |
|---|---|---|
| Endogenous (`M_.endo_nbr`) | **389** | repin_supp_report.txt (live M_) |
| Exogenous shocks (`M_.exo_nbr`) | **90** | repin_supp_report.txt |
| Parameters (`M_.param_nbr`) | **632** | post `kappa_debt` split (was 631; +1 `kappa_debt_fiscal`) |
| Auxiliary vars | **46** (13 diff + 33 lag>=2) | compile log |
| max\|static resid @ dr.ys\| | 4.441e-16 | all gates |

> OLD paper quotes **373 / 80 / 553**. All stale. New canonical: **389 / 90 / 632 / 46 aux.**
> (Param count 631→632 from the 2026-06-28 `kappa_debt` name-collision fix: the fiscal transfer-rule
> speed was renamed `kappa_debt_fiscal=0.05`, breaking a silent last-wins override to 0.3 by the housing
> net-equity weight `kappa_debt=0.3`. Fiscal block is report-only → all headline IRFs BIT-IDENTICAL,
> verified `yhat_au −0.3708% @Q7 / s_gap −0.9949% @Q5` unchanged. Gate PASS.)

| Regime | BK | max\|eig\| | n_exp / nsfwrd | Gate |
|---|---|---|---|---|
| **VAR (REGIME=0, PRODUCTION)** | purely backward (max\|Jp1\|<1e-10) | **1.000000** | unit roots OK (I(1) levels) | PASS (`check_bk_var`) |
| **HYBRID (REGIME=2)** | n_exp == nsfwrd | **1.086959** (band <=1.088167) | **3 / 3** | PASS (`check_bk`) |
| **full-MCE (REGIME=1)** | n_exp == nsfwrd | **1.961569** (band <=3.0) | **11 / 11** | PASS (`check_bk`) |

The THREE regimes via `-DREGIME=N`: 0=VAR backward (production), 1=full-MCE (all PV forward),
2=HYBRID (financial-markets-only forward jumpers: pv_i / pv_i_uip / pv_r_lh_gap). `check_bk.m`
default = REGIME=2.

---

## B. MONETARY IRF — 100bp `eps_i` tightening (scale 0.25/σ ≈ 2.26), by regime

| Variable (peak) | VAR / R0 (PRODUCTION) | full-MCE / R1 | HYBRID / R2 |
|---|---|---|---|
| Output gap ŷ^au | **−0.3708% @Q7** | −0.3786% @Q7 | −0.4150% @Q7 |
| Real GDP ln Q | **−0.3938% @Q8** | −0.4414% @Q8 | −0.5222% @Q16 |
| VA-price infl π^Q (ann pp) | **−0.2458 @Q4** | −0.0617 @Q3 | −0.2595 @Q4 |
| Exchange rate s^gap | **−0.9950% @Q5** | −0.5613% | −0.8223% |
| CPI π_au (%/q) | −0.0466 @Q4 | — | −0.0493 @Q4 |
| Wage π_w (%/q) | −0.1469 @Q4 | — | −0.1504 @Q4 |
| nfa_gdp (report-only) | — | −0.2361% | −0.2226% |

> **NEW HEADLINE (PRODUCTION VAR):** 100bp tightening → **output-gap trough −0.371% @Q7, real-GDP
> trough −0.394% @Q8, s_gap −0.995% @Q5, CPI −0.047%/q.** Old paper headline −0.329% is STALE.
> Forward regimes AMPLIFY (HYBRID ŷ −0.415%, MCE −0.379% > VAR −0.371%): the financial forward
> jumpers deepen transmission. The Jun-27 commodity-FX-RER-trend merge did NOT move the VAR
> monetary gap dynamics (its permanent channel was moment-validated/reverted, f2949b8).

### B.1 Monetary IRF — full production-VAR variable peaks (`paper_irf_peaks.txt`, scale 2.26)
ln_Q −0.3938 @Q8 · yhat_au −0.3708 @Q7 · pi_au −0.0466 @Q4 · dln_c −0.2333 @Q2 · dln_ib −0.2665 @Q3 ·
dln_ih −0.2332 @Q4 · dln_n −0.0809 @Q3 · s_gap −0.9950 @Q5 · i_10y −0.0365 @Q15 · piQ −0.0615 @Q4 ·
pi_w −0.1469 @Q4 · pi_c −0.0597 @Q4. (Long-run: all revert to ≈0; ln_Q end −0.0145% @Q200.)

### B.2 Monetary — housing/wealth signatures (production VAR, `repin_supp_report.txt`, 100bp)
ph_gap −1.224% @Q7 (house prices) · wealth_gap −0.859% @Q18 · prop_H_real_gap −0.889% @Q11 ·
to_gap (turnover) −0.692% @Q7 · d2y_gap (leverage) −0.179% @Q9 · dln_ih −0.233% @Q4 · uc_k +0.078 @Q1.
(NB: DSR_gap, nfa_gdp, pcom_gap are report-only accounting variables in non-×100 units — do not quote
as %; cross-check before use.)

---

## C. NON-MONETARY IRF PEAKS — PRODUCTION VAR (`paper_irf_peaks.txt`, doctrine-honest scales)

**1pp foreign demand** (eps_q_us, scale 0.90): ln_Q +0.0587 @Q40 · yhat_au +0.0432 @Q4 · pi_au +0.0103 ·
s_gap **−0.5283 @Q19 (AUD depreciates)** · piQ +0.0645 · dln_ib +0.0465 @Q12. Mildly expansionary.

**10% commodity boom** (eps_pcom, scale 1.54): ln_Q **+0.4490 @Q40** · yhat_au **−0.1324 @Q8** (early gap
dip, demand lags supply) · pi_au +0.1395 @Q1 · dln_ib +0.6885 @Q2 · s_gap **−4.1306 @Q12 (AUD appreciates)** ·
piQ **+1.4489 @Q1** · pi_c +0.0501 · pi_w +0.0877. Slow capacity-export cycle; lnQ climbs to +0.45% by Q40
while the gap dips negative early. Housing: ph_gap +0.270 @Q4, wealth_gap +0.082, prop_H_real_gap +0.409
(the ToT→property-income→consumption Option-A channel, small).

**1pp cost-push** (eps_pQ_nm, scale 1.43): pi_au **+0.8191 @Q1** · piQ +1.0450 · pi_c **+1.1198 @Q1** ·
pi_w +0.9661 · s_gap +5.2620 @Q2 (depreciation) · dln_ib −2.3911 @Q3 · ln_Q +0.1449 @Q2.

**1pp govt spending** (eps_g, scale 3.33): ln_Q **+0.3915 @Q4** · yhat_au +0.3900 @Q4 · dln_c −0.0797 ·
dln_ih +0.0554 · s_gap −0.1124 · pi_au +0.0004. > **CHANGED:** old paper quoted govt ln_Q +1.49% @Q40
/ +1.19%; the demand-determined-non-market rebuild now gives **+0.39% @Q4** (tax-financed own-production
provision = supply-side, not a large demand multiplier).

**100bp term premium** (eps_tp, scale 5.00): ln_Q −0.2544 @Q9 · yhat_au −0.1953 @Q7 · s_gap −1.3146 @Q6 ·
i_10y +0.2500 @Q1 (one-for-one) · dln_ib −0.5732 @Q4 · pi_au +0.0293.

---

## D. PERMANENT / LONG-RUN COHERENCE (production VAR; `diag_supply_shocks`, `probe_pop`, `permanent_fx_irf`)

| Permanent shock | Long-run GDP (ln_Q) | Verdict |
|---|---|---|
| **+1% population** (eps_pop_bar) | **+0.991% (ratio 0.991)**, per-capita ≈0 | 1:1 ✓ |
| **−1pp NAIRU** (eps_ustar, ρ→1) | **+1.05%** (emprate +0.0105) | NAIRU → effective labour supply ✓ |
| **+1% trend hours** (eps_hstar, ρ→1) | **+1.000%** | intensive margin 1:1 ✓ |
| **+1% participation** (eps_lfpstar) | scales to potential | ✓ |
| **+1 s.d. TFP** (eps_gprod) | **+1.068%** (≈1:1, Harrod-neutral) | TFP→GDP 1:1 ✓ |
| **+1 s.d. labour-aug TFP** (eps_lambdaN_LR) | +0.099% (permanent) | ✓ |

### D.1 Permanent exchange-rate pass-through (`permanent_fx_irf_report.txt`, eps_e_perm +1σ, @Q200)
Permanent FX move e_level @Q200 = 0.01000 (normaliser). Pass-through = price-level@Q200 / FX move:
| Price level | @Q200 | **pass-through** |
|---|---|---|
| Import (non-energy) p_M_ne_level | +0.00571 | **0.571** |
| Energy import p_M_e_level | +0.00805 | **0.805** |
| Export p_X_level | +0.00688 | **0.688** |
| VA price (non-mining) pQ_level_nm | +0.00025 | **0.025** |
| Consumer p_C_level | +0.00143 | **0.143** |
Real-neutrality confirmed: ln_Q, s_gap, yhat_au @Q200 ≈ 0. **Border ERPT fast/near-complete; low only at
the consumer (0.143) and on domestic VA (0.025).** (Old paper consumer figure 0.151 → now **0.143**.)

### D.2 Permanent terms-of-trade (eps_tot_perm, the new Dutch-disease RER trend, `repin_supp_report.txt`)
Real-neutral on the GDP LEVEL (ln_Q @Q200 ≈ 0), but a **permanent real-exchange-rate trend**: s_gap
@Q200 = +0.0725 (permanent appreciation), nfa_gdp drifts (report-only). pcom_gap −5.0 (1σ=0.05). The
Dutch-disease shows as a permanent relative-price/RER shift, not a permanent output loss.

---

## E. HOUSING / WEALTH / FISCAL-PROPERTY SIGNATURES (production VAR, `repin_supp_report.txt`)

**House-price shock** (eps_ph, 1 s.d.=0.0162): ph_gap +2.156% @Q2 · wealth_gap +0.660% @Q6 ·
prop_H_real_gap +1.118% · ln_C +0.219% @Q9 · ln_Q +0.071% @Q4 · dln_ih +1.026%. (Wealth→consumption→GDP
arc; matches the documented +0.67%→+0.18%→+0.06% signature.)

**+1pp stamp duty** (eps_stamp=0.01): ph_gap **−1.721% @Q8** · wealth_gap −0.739% · ln_C **−0.407% @Q24** ·
to_gap (turnover) −4.694% · d2y_gap (leverage) −1.331% · ln_IH −0.778% · dln_ih −0.271%. (Stamp-duty
capitalisation → house price → wealth → consumption; matches "+1pp duty → house −1.7%, C −0.41%".)

**Financial-wealth shock** (eps_fw, 1 s.d.=0.02): wealth_gap +0.271% · ln_C +0.036% · ln_Q +0.007%. Small.

**Leverage shock** (eps_d2y, 1 s.d.=0.5): wealth_gap −3.03% (net-equity channel) · ln_C −0.357% · ln_Q −0.078%.
**Turnover shock** (eps_to, 1 s.d.=0.5): wealth_gap −0.991% · ln_C −0.135%. Order-1, modest.

---

## F. SUPPLY / SECTOR SHOCK PEAKS (production VAR, 1 s.d., `probe_shocks_R0.txt`)
eps_pQ_nm (cost-push, 1σ): pi_au +0.571 · s_gap +3.670 · pi_w +0.674 · ln_Q +0.101.
eps_w (wage push, 1σ): pi_au +0.052 · pi_w +0.199 · s_gap +0.379.
eps_nmk (non-market, 1σ): yhat_au +0.132 · ln_Q +0.132.
eps_y_nmk +0.012 · eps_gprod ln_Q +1.068 (LR) · eps_lambdaN_LR ln_Q +0.099 (LR).

---

## G. STOCHASTIC MOMENTS (REGIME=0, `check_moments_report.txt`, N=20000)
sim vs data std ratios (target O(1)): yhat_au 1.76 · dln_c 1.02 · dln_ib 1.72 · pi_au 1.33 · pi_w 0.79 ·
i_au 3.12 · i_10y 0.61 · yhat_us 0.99 · s_gap 4.08 (deliberate UIP-calibrated FX variance, not a bug).
COVID inflates data stds. Non-farm carve: std(yhat_au) 1.835 ≈ std(yhat_nonfarm) 1.831 (farm weather adds 0.004).

## H. CAVEATS / UNITS
- Report-only accounting variables in NON-×100 units (do NOT quote as % without recheck): `DSR_gap`,
  `nfa_gdp`, `pcom_gap`, `d2y_gap`/`to_gap` at large shock sizes. Quote the housing/wealth peaks from §E
  (these were taken at policy/1σ sizes and are sane).
- `ln_C` monetary level peak (−1.87% manual-T/R) is a cumulative-level figure; the headline consumption
  number is the growth-rate `dln_c −0.233%/q`. Cross-check ln_C via `oo_.irfs` before quoting a level.
- Estimation coefficients: harvest from `data/pac_blocks/results_*.txt` (108 files) + the `au_pac.mod`
  parameter block — see the model_spec/ block files for per-block ESTIMATED/IMPOSED/CALIBRATED status.
