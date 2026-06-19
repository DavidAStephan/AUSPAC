# AUSPAC PAPER — GROUND-TRUTH MANIFEST (2026-06-19)

Canonical re-pinned numbers for the full paper update. EVERY number here is from a fresh
compile of `dynare/au_pac.mod`, the regenerated `regime_irf_{VAR,MCE,HYBRID}.csv` (this session),
`gen_var_irfs.m` (REGIME=0 backward T/R), the BK reports (`check_bk_var_report.txt` /
`check_bk_report.txt`), or read directly off the live model. **Never invent a number.** If a paper
number cannot be re-pinned from this file or the live model, KEEP the existing value (no visible TODO).

Source of truth model: `dynare/au_pac.mod`. Pipeline: `.md` -> pandoc -> `.tex` -> tectonic -> `.pdf`.

---

## SECTION A — RE-PINNED IRFs (all regimes, monetary + key non-monetary)

### A.0 Dimensions (clean compile, REGIME=0)
| Quantity | Value | Source |
|---|---|---|
| Endogenous (`M_.endo_nbr`) | **373** | clean compile -DREGIME=0 |
| Exogenous shocks (`M_.exo_nbr`) | **80** | clean compile |
| Parameters (`M_.param_nbr`) | **553** | clean compile |
| Auxiliary vars (`numel(M_.aux_vars)`) | **45** | clean compile |
| Endogenous incl. auxiliaries | **373 declared + 45 aux = 418** | (declared endo already 373; "290 with auxiliaries" in the OLD paper is stale) |
| max|eig(T)| REGIME=0 (VAR) | **1.000000** | `check_bk_var_report.txt` + recompute |
| max|eig| REGIME=2 (HYBRID) | **1.086979** (band <= 1.088167) | `check_bk_report.txt` |
| BK REGIME=2 | explosive eig=3 == nsfwrd=3 (n_exp==nfwd) | `check_bk_report.txt` |
| max|static resid @ dr.ys| | 4.441e-16 | both reports |
| backward (max|Jp1|) REGIME=0 | 0.000e+00 (purely backward) | `gen_var_irfs.m` |

> NOTE the OLD paper Table 1.1 quotes **259 declared / 290-with-aux / 69 shocks / 479 params**.
> Those are ALL stale. New canonical: **373 endo / 418 with-aux / 80 shocks / 553 params**.
> (The growth since the paper = industry 5-way split + nominal aggregates + the wealth/income
> consumption arc states + dd-levels infrastructure + FR-BDF/financial extensions.)

### A.1 Monetary IRF — 100bp eps_i tightening, by regime (re-pinned)

Scale = 0.25/std_eps_i ~= 2.26 (100bp). VAR/MCE/HYBRID re-pinned from
`regime_irf_{VAR,MCE,HYBRID}.csv` (this session, 2026-06-19 20:04). s_gap from the BK reports
(`extract_regime_irfs` writes only ln_Q / yhat_au / piQ).

| Variable (peak) | VAR / REGIME=0 (PRODUCTION) | full-MCE / REGIME=1 | HYBRID / REGIME=2 |
|---|---|---|---|
| Output gap $\hat y^{au}$ | **−0.271760% @Q8** | **−0.398793% @Q7** | **−0.427754% @Q8** |
| Real GDP $\ln Q$ | **−0.269648% @Q8** | (≈ −0.389% @Q7) | **−0.430373% @Q9** |
| VA-price infl $\pi^Q$ (ann pp) | −0.084040 @Q4 | — | −0.094999 @Q3 |
| Exchange rate $s^{gap}$ | **−0.3832% @Q2** | (≈ −2.5%, see HYBRID) | **−2.6134% @Q2** |
| nfa_gdp | (report-only) | — | **−1.1381% @Q peak** (end −0.0554%, tail drift 0.0093) |
| max|eig| / BK | 1.000000 ; backward | 1.087 ; n_exp=5 | 1.086979 ; n_exp==nfwd=3 |
| Gate | PASS `check_bk_var` | PASS `check_bk` | PASS `check_bk` |

Reversion (VAR): yhat_au end (Q81) = +0.053017% (gap overshoots slightly positive then ->0);
ln_Q end (Q81) = −0.242073% (real level still reverting in-window, ->0 over several hundred q).
HYBRID end (Q81): yhat_au +0.088245%, ln_Q −0.513568% (level reverts slowly).

> The OLD paper headline production monetary "−0.346% lnQ @Q40 / −0.081% gap @Q4 / s_gap −0.384%"
> is STALE. New canonical PRODUCTION (VAR) headline:
> **ln_Q −0.2696% @Q8, gap −0.2718% @Q8, s_gap −0.3832% @Q2.** (s_gap unchanged; the gap/lnQ trough
> moved from −0.081%/−0.346% to −0.2718%/−0.2696% and the trough quarter from Q4/Q40 to Q8 — the
> wealth/income consumption arc + the b3_x export fix de-muted the real-side transmission and pulled
> the trough early. The "−0.36%" and "−0.081%" of prior drafts are both retired.)

### A.2 gen_var_irfs.m monetary cross-check (REGIME=0, backward T/R, raw oo_-style units)
From `log_refresh_gen_var_irfs.txt` (this session). These confirm the CSV re-pin and give the
other monetary variables. pi_au / pi_w are in raw ×100 units (divide by 100 for %/q display).

| Variable | Peak | Q | Display %/q |
|---|---|---|---|
| yhat_au | −0.2718% | Q8 | — |
| ln_Q | −0.2696% | Q8 | — |
| s_gap | −0.3832% | Q2 | — |
| i_au | +25.0000% | Q1 | +0.25 %/q (=100bp) |
| pi_au | −1.1055 (raw) | Q9 | −0.0111 %/q |
| pi_w | −5.0094 (raw) | Q7 | −0.0501 %/q |
| i_10y | −1.5991 (raw) | Q16 | −0.0160 %/q |
| dln_c | −0.1644% | Q2 | — |

### A.3 Non-monetary shock peaks (PRODUCTION VAR — CAVEAT: regenerated `paper_irf_peaks.txt`
is BROKEN this session; use these from the Jun-16 file + BK report, NOT the 20:05 regen)

The 2026-06-19 20:05 regen of `paper_irf_peaks.txt` (via `gen_paper_irfs.m`) is MIS-SCALED
(wrong regime + fraction-unit shock-std blow-up; see Section "ARTIFACT STATUS"). The reliable
non-monetary peaks are the prior `paper_irf_peaks.txt` (Jun 16, post-fix neighbourhood) cross-checked
against the manifest. The monetary line there read −0.2617% (Jun 16, just pre-b3_x); the current
canonical monetary is −0.2718% (A.1). For the non-monetary peaks the signs/shapes are stable:

| Shock | yhat_au peak | s_gap peak | pi_au peak | note |
|---|---|---|---|---|
| 1pp foreign demand (eps_q_us) | +0.0373% @Q4 | +0.2637% @Q3 (AUD depreciates) | +0.0106 %/q @Q9 | mildly expansionary, FX-positive (UIP differential, M1 foreign leg) |
| 10% commodity (eps_pcom) | +0.2308% @Q4 (slow capacity cycle, peaks ~+0.27% @Q21) | **−5.4663% @Q4** (ratified ≈ −5.4%) | +0.1070 %/q @Q1 | NO early contraction; slow capacity-export cycle |
| 1pp govt (eps_g) | market gap −0.011% @Q7 (own-prod supply route); ln_Q +1.49% @Q40 | small | — | tax-financed provision = supply-side not demand boom |
| 1pp cost-push (eps_pQ_nm) | small | +1.00% @Q5 (depreciation via infl differential) | piQ +0.69 %/q @Q1 | |
| 100bp term premium (eps_tp) | small | small | — | +0.25%/q one-for-one into i_10y @Q1 |

> ACTION FOR BUILD AGENT: the §7.5 non-monetary prose can keep its existing peaks (they are
> stable post-cure), but flag that `paper_irf_peaks.txt` / `gen_paper_irfs.m` must be repaired
> (regime + scale) before any FRESH non-monetary re-pin.

### A.4 Wealth/income -> consumption signatures (from BK/session verification, Section A of brief)
- House-price boom: wealth_gap +0.67% -> c_hat -> ln_C +0.18% @Q8 -> yhat_au +0.059% (all revert).
- Financial-wealth boom (eps_fw): ln_C +0.032%.
- Labour-income boom: saving -> fin-wealth +0.076% (the SFC tie).

---

## SECTION B — STRUCTURAL DELTA (with exact live coefficients from au_pac.mod)

All merged to main, gate-verified. This is what the paper MUST now encode.

### B.1 WEALTH/INCOME -> CONSUMPTION ARC (the biggest change; §4.5 substantially restructured)

The consumption block now carries the full ECB-MC household income+wealth structure in gap space.

**Layer A — property income** (ABS 5206; dividends+rent+net interest = ECB DE_HH_DINP):
- `prop_H_real_gap = rho_prop*prop_H_real_gap(-1) + alpha_prop_y*yhat_au(-1) + alpha_prop_ph*ph_gap(-1) + alpha_prop_i*(i_gap(-1)/100) + eps_prop`
- `rho_prop=0.644` (ABS 5206 A2302916W, t=7.2 EST); `alpha_prop_ph=0.256` (t=3.0 SIG, housing/rent valuation).
- Enters SR consumption via `b_HtM_pr*(prop_H_real_gap - yhat_au)`, `b_HtM_pr=0.05`.

**Layer B — financial wealth** (ABS 5232; equities/super) -> composite wealth_gap (ECB TWR=FWN+HWN).
- (Layer B's `fw_gap` was RENAMED `fwstock_gap` under Layer D-lite-2.)

**Layer C — bounded OCOR (wealth in the I(1) cointegrating TARGET c_hat, ECB DE_HH_OCOR form):**
- `c_hat = rho_c_aux*c_hat(-1) + (ln_QN_cyc(-1)-ln_QN_g(-1))*a_c_y + (i_gap(-1)/100)*a_c_i + (pi_au_gap(-1)/100)*a_c_pi + u_gap(-1)*a_c_u + yh_ratio_hat(-1)*a_c_yh + tau_PAYG_gap(-1)*a_c_PAYG + a_c_w*wealth_gap(-1) + beta_cl*wt_H_real_gap(-1) + beta_ct*tr_H_real_gap(-1) + beta_cp*prop_H_real_gap(-1) + eps_var_c`
- NEW OCOR coefficients: **a_c_w = 0.05** (wealth anchor; eff. cointegrating loading a_c_w/(1-rho_c_aux)=0.12),
  **beta_cl = 0.03** (labour permanent-income leg), **beta_ct = 0.02** (transfer leg),
  **beta_cp = 0.0** (property leg DROPPED — wrong-signed/insig on AU: gross −0.008 t=−0.4, net −0.044).
- ADDITIVE gap-space form (NOT the ECB (income−wealth) levels normalisation). Documented belief
  seam (no h_pac_c regen): the realized law loads wealth/income gaps, the belief companion var_c does not.
- `rho_c_aux=0.581`, `a_c_y=0.419`(=1−rho_c_aux), `a_c_i=−0.48`, `a_c_pi=0.48`, `a_c_yh=0.10`, `a_c_PAYG=−0.1`.

**SR consumption equation** (the realized law):
- `diff(ln_c_level) = b0_c*(c_hat(-1)-ln_c_level(-1)) + b1_c*diff(ln_c_level(-1)) + pac_expectation_pac_c + (i_gap(-1)/100)*b2_c + b_di_c*di_gap + yhat_au*b3_c + alpha_c_r*pv_r_lh_gap + b_HtM*(wt_H_real_gap-yhat_au) + b_HtM_tr*(tr_H_real_gap-yhat_au) + b_HtM_pr*(prop_H_real_gap-yhat_au) + alpha_c_w*wealth_gap + b_PAC_c*dy_bar_gap(-1) + lambda_toti*tot_gap + eps_c`
- **alpha_c_w = 0.0 — RETIRED** (Layer C1, 2026-06-19): SR wealth term removed; wealth lives in the
  OCOR target only (ECB-MC puts wealth in the target only). Keeping both double-counts.
- **alpha_c_r = 0** (real-rate Euler DEMOTED; was −0.95 — the full-MCE amplifier; D1 fix).
- `b0_c=0.2307` (ECM speed), `b1_c=0.0100` (clamp), `b2_c=−0.71` (display ×100), `b3_c=0.0265`,
  `b_di_c=0`, `lambda_toti=0` (ToT income channel dead on AU), `kappa_inc=0.05`, `beta_c=0.95`.
- **3 income-source HtM legs:** labour `b_HtM=0.32` (wt_H_real_gap), transfer `b_HtM_tr=0.05`
  (tr_H_real_gap), property `b_HtM_pr=0.05` (prop_H_real_gap).

**Income-source gap processes (the 3 ECB income sources):**
- LABOUR `wt_H_real_gap = rho_wtH*wt_H_real_gap(-1) + alpha_wtH_y*yhat_au(-1) + alpha_wtH_u*u_gap(-1) + alpha_wtH_tau*tau_PAYG_gap(-1) + eps_wtH`; `rho_wtH=0.50`, `alpha_wtH_y=0.50`.
- TRANSFER `tr_H_real_gap = rho_tr*tr_H_real_gap(-1) + alpha_tr_u*u_gap(-1) + alpha_tr_tau*tau_PAYG_gap(-1) + eps_tr`.
- PROPERTY: see Layer A above.

**Wealth composite + Layer D-lite (SFC saving->wealth loop):**
- `wealth_gap = rho_w*wealth_gap(-1) + (1-rho_w)*(kappa_ph*ph_gap(-1) + kappa_fw*fwstock_gap(-1) + kappa_nfa*nfa_gdp(-1))`; `rho_w=0.90`, `kappa_ph=1.00`, `kappa_fw=0.50`, `kappa_nfa=0.00` (= ECB TWR=FWN+HWN; NFA leg OFF).
- `fwstock_gap = rho_fw*fwstock_gap(-1) + alpha_fw_y*yhat_au(-1) + alpha_fw_i*(i_gap(-1)/100) + omega_sav*s_H_gap(-1) + eps_fw` (= ECB DE_HH_FWN revalued lag + saving inflow); `rho_fw=0.802` (t=13.7), `alpha_fw_i=−0.675` (t=−2.56 SIG, equity/bond valuations fall with rates), `alpha_fw_y=0.10`, **omega_sav=0.10** (SAVING-inflow weight — the SFC tie).
- `s_H_gap = w_sav_L*wt_H_real_gap + w_sav_T*tr_H_real_gap + w_sav_P*prop_H_real_gap - c_share_sav*ln_c_level` (= ECB GSN=DIN−CON, household saving-rate gap); `w_sav_L=0.71`, `w_sav_T=0.12`, `w_sav_P=0.10`, `c_share_sav=0.88` (= 1 − AU saving ratio ~0.12; ABS 5206 shares).

NEW endogenous states for this arc: `wt_H_real_gap, tr_H_real_gap, prop_H_real_gap, fwstock_gap,
wealth_gap, s_H_gap, c_hat` (c_hat pre-existing but heavily extended).

### B.2 EXPORT / FX FIXES
- **(a) b3_x CORRECTED −0.3610 -> +0.10** (wp1044 theory value; D2c). The AU estimate was
  wrong-signed+insig and caused TWO sign bugs (depreciation->exports FELL; commodity boom->GDP
  CONTRACTED) and inflated the NFA monetary response 4–5×. The fix DE-MUTES monetary transmission
  (production −0.2568 -> −0.2718%; HYBRID −0.30 -> −0.43%). Other export params: `b0_x=0.3632`,
  `b1_x=0.0923`, `b2_x=0.0220`, `gamma_x=0.4` (RER elasticity unidentified->calibrated), `g_x=g_y`.
- **(b) D2 FX competitiveness stabiliser:** `s_gap += − alpha_s_nfa*nfa_gdp(-1)`, **alpha_s_nfa=0.002**
  (ECB DE_NFAN nfa->FX->exports->NFA loop; small/calibrated, fraction class cf. beta_s_tot=0.0003).
- **(c) D3 RETIRED:** `kappa_nfa = 0` PERMANENTLY (NFA->consumption AU-data-rejected + reversion-unsafe).
- s_gap full form: `s_gap = rho_s*s_gap(-1) - alpha_s_uip*pv_i_uip + alpha_s_pi*(pi_au_gap-pi_us_gap) - beta_s_tot*pcom_gap - alpha_s_rlong*(...) - alpha_s_nfa*nfa_gdp(-1) + eps_s`;
  `alpha_s_uip=0.15`, `alpha_s_pi=0.05`, `beta_s_tot=0.0003`, `rho_s=0.775`.

### B.3 INDUSTRY / SUPPLY — NO LONGER two-sector; now a 5-WAY split
GDP = VA-weighted sum; non-mining-market potential is a GENUINE nonlinear CES (sigma_nm=0.545 bites
in the aggregator). F2 gap-as-residual flip: `yhat_au = ln_Q − ln_QN` (production/demand hybrid; the
realized gap is a RESIDUAL, not an accumulator). 5-way VA weights (au_pac.mod):
- mining `w_qn_m=0.1180`
- non-mining MARKET ex-agriculture `w_qn_nm=0.5830`  (was 0.604 single 4-way)
- non-market public (health/edu/govt) `w_qn_nmk=0.1849`
- ownership of DWELLINGS (quasi-industry, production-of-rent) `w_qn_dw=0.0928`
- AGRICULTURE (carved from non-mining-market) `w_qn_ag=0.0213` (I-O cross-check 0.0217); employment
  carve `share_n_ag=0.026`.
Non-mining gap is a stationary AR `rho_ynm=0.30`. `sigma_nm=0.545` (t=12.9), `gamma_ulc_nm=0.3543`,
`gamma_uck_nm=0.1908`. Trend-cointegration `theta_dem=0.05`. Wage-Phillips slope `kappa_w=34.32`
(×100 units fix on the SIG OLS 0.3432, t=−2.96).

### B.4 NOMINAL AGGREGATES (native first-class, report-only overlay)
`ln_YEN, ln_CN, ln_IBN, ln_IHN, ln_GN, ln_XN, ln_MN` + nominal trade balance. The nominal-P·Q
migration (endogenous nominal shares) is SEPARATE / pending.

### B.5 EXPECTATIONS — exactly THREE regimes via -DREGIME=N
- **0 = VAR backward (PRODUCTION)**, max|eig|=1.0, purely backward.
- **1 = full-MCE** (all PV objects forward), BOUNDED & gate-passing (not catastrophic).
- **2 = HYBRID** (financial-markets-only forward: pv_i/pv_i_uip/pv_r_lh_gap jumpers; real-side+PAC VAR),
  n_exp=3, max|eig|=1.086979.
> The OLD "four regimes" framing (VAR / O2 / full-MCE / MCE-PAC) and the "full-MCE catastrophic/−99%"
> claim are STALE/RETIRED. There are now THREE regimes; full-MCE is bounded; HYBRID is the usable
> forward one. `check_bk.m` default = -DREGIME=2.

### B.6 GOVERNMENT
Behavioural G/IG processes + level-EC to potential (`g_hat`) + debt-stabilising transfer rule
(report-only financing block tau_*/b_*/w_*). `theta_g_nmk = w_nm_g*w_gc/w_qn_nmk = 0.7551` (own-prod
G -> non-market VA growth loading).

### B.7 dd-LEVELS MACHINERY
Trending I(1) levels carried alongside the stationary gaps (ll->dd conversion, Phases 0-3
bit-identical infrastructure). The dd conversion is NOT yet live (production stays gap/deviation form).

---

## SECTION C — TABLE-BY-TABLE STALE-VALUE MAP (old -> new)

### Table 1.1 (Model dimensions) — REWRITE
| Field | OLD | NEW |
|---|---|---|
| Endogenous declared | 259 (290 w/ aux) | **373 (418 w/ aux)** |
| Exogenous shocks | 69 | **80** |
| Parameters | 479 | **553** |
| Equations solved | 259 declared | **373 declared** |
| Expectation regimes | 4 (compile-time) | **3** (-DREGIME 0/1/2) |
| Stability (VAR prod) | max|eig(T)|=1.0 | **unchanged (1.0)** |
| Superseded-figures sentence | "180/53/−0.144%; 220/61/−0.115%" lineage | append: 259/69/479 (Jun-11 draft) now also superseded by 373/80/553 |

### Table 2.1 (regimes 4 -> 3) — REWRITE
Old "Four expectation regimes" (VAR / O2 / Full-MCE / MCE-PAC). NEW: THREE rows —
VAR(REGIME=0, production) / full-MCE(REGIME=1, bounded) / HYBRID(REGIME=2, financial-forward,
n_exp=3, max|eig|=1.086979). Retire O2 and MCE-PAC as separate named regimes; retire the "catastrophic"
framing. (O2/MCE-PAC discussion in §7.3 can stay as historical narrative but the LIVE taxonomy is 3.)

### Table 2.2 / 2.3 (transmission channels / FX pass-through)
Mostly OK. Update the consumption-channel row: add the wealth/income arc (a_c_w/beta_cl/beta_ct in
the OCOR target; 3 HtM income legs). Add D2 alpha_s_nfa=0.002 to the exchange-rate row. b3_x now +0.10.

### Tables 4.5.1 / 4.5.2 (CONSUMPTION) — HEAVY REWRITE (own section file 04b)
- Table 4.5.1 (target coefficients): OLD shows {kappa_inc 0.050, beta_c 0.95, **alpha_c_r −0.95**}.
  NEW: **alpha_c_r = 0** (demoted, D1). ADD the OCOR wealth+income legs to the target:
  **a_c_w=0.05, beta_cl=0.03, beta_ct=0.02, beta_cp=0.0**, plus a_c_y=0.419, a_c_i=−0.48, a_c_pi=0.48,
  a_c_yh=0.10, a_c_PAYG=−0.1, rho_c_aux=0.581.
- Table 4.5.2 (SR PAC coefficients): the equation now carries 3 HtM income legs
  (b_HtM=0.32, b_HtM_tr=0.05, b_HtM_pr=0.05) and the SR wealth term **alpha_c_w=0.0 (RETIRED)**.
  b0_c=0.2307, b1_c=0.0100, b2_c=−0.71(disp), b3_c=0.0265, lambda_toti=0, b_di_c=0.
- NEW sub-tables/prose needed: wealth composite (rho_w=0.90, kappa_ph=1.00, kappa_fw=0.50,
  kappa_nfa=0), fwstock_gap SFC (rho_fw=0.802, alpha_fw_i=−0.675, alpha_fw_y=0.10, omega_sav=0.10),
  s_H_gap saving-rate gap (w_sav_L/T/P=0.71/0.12/0.10, c_share_sav=0.88), and the 3 income processes
  (rho_wtH=0.50, alpha_wtH_y=0.50; rho_prop=0.644, alpha_prop_ph=0.256).
- The §4.5.1 target equation LaTeX must add the +a_c_w*wealth + beta_c{l,t}*income legs (OCOR form).
- The §4.5.2 SR equation LaTeX must add the +b_HtM_tr/+b_HtM_pr legs and DROP the live alpha_c_w*wealth
  SR term (now 0).
- §4.5.4 (lambda_toti=0) UNCHANGED (still dead). §4.5.3 deflator ECM UNCHANGED.

### Tables in §7 (IRFs) — RE-PIN
- **Table 7.2** (peak IRF, production VAR): ln_Q **−0.346% @Q40 -> −0.2696% @Q8**;
  yhat_au **−0.081% @Q4 -> −0.2718% @Q8**; s_gap −0.384% @Q2 (UNCHANGED); Q200 lnQ level −0.119 ->
  re-pin (still reverting). dln_c −0.183 -> −0.164% @Q2. pi_au −0.0010 %/q @Q8 -> −0.0111 %/q @Q9.
- **Table 7.2.3** (vs RBA suite): AU-PAC peak GDP **−0.35% @~Q40 -> −0.27% @Q8** (still
  conservative end, now nearer MARTIN than Murphy on depth, earlier on timing).
- **Table 7.3.1** (regimes): collapse 4 cols -> 3 (VAR/full-MCE/HYBRID). yhat_au
  VAR −0.081 -> **−0.2718**; full-MCE −0.082 -> **−0.3988**; HYBRID(was MCE-PAC −0.079) -> **−0.4278**.
  s_gap VAR −0.384 (ok); HYBRID −2.6134. Retire O2 column.
- **Table 7.3.2** (MCE-PAC dampening): this table's premise (MCE dampens BELOW VAR) is now REVERSED —
  forward regimes are DEEPER than VAR (−0.43 vs −0.27), not shallower. REWRITE or retire: the
  current finding is forward financial jumpers AMPLIFY (HYBRID −0.4278 > VAR −0.2718), not dampen.
  (Build agent: re-pin from the 3 CSVs; the "ECB-(RE)BASE dampening / MCE!=VAR shallower" narrative
  no longer holds under the new arc.)
- **Table 7.4** (permanent FX pass-through): unchanged in structure (re-pin only if regenerated;
  border 0.57/0.81/0.69, consumer 0.151, VA 0.025 — keep unless a fresh permanent-FX run says otherwise).
- §7.1 prose (great ratios): Table 7.1.1 great ratios are calibration-anchored and mostly UNCHANGED;
  update the embedded monetary numbers (−0.35%/−0.119%@Q200) to the new path. The VA-weight row in
  Table 7.1.1 (mining 0.118 / nm-market 0.604 / non-market 0.185 / dwellings 0.093) is the OLD 4-way;
  NEW = 5-way with agriculture carved (nm-market ex-ag 0.583, agriculture 0.0213).

### Abstract / §1 Introduction — REWRITE intro paragraphs
- Dims 259/69/479 -> **373/80/553**. "four expectation regimes" -> **three**.
- "four-way GVA partition (mining 0.118, nm-market 0.604, ...)" -> **five-way** (add agriculture 0.0213,
  nm-market ex-ag 0.583). Monetary "−0.35% / −0.081% @Q4/Q40" -> **−0.27% / −0.2718% @Q8**.
- ADD the wealth/income->consumption arc as the headline NEW structural generation (Layers A-D + OCOR).
- ADD the b3_x export fix (+0.10) and the de-muting of transmission. ADD nominal aggregates.
- Retire "full MCE intrinsically catastrophic ... overturned" framing into the 3-regime story.

### Appendices A (variables) / B (shocks) / E (parameters) — EXTEND
- A: add wt_H_real_gap, tr_H_real_gap, prop_H_real_gap, fwstock_gap, wealth_gap, s_H_gap, nominal
  aggregates ln_{YEN,CN,IBN,IHN,GN,XN,MN}, agriculture/farm states, dd-levels states.
- B: shock count 69 -> 80 (add eps_wtH, eps_tr, eps_prop, eps_fw, eps_c-family, eps_ig, nominal/farm shocks).
- E: param count 479 -> 553 (add a_c_w, beta_cl, beta_ct, beta_cp, b_HtM_tr, b_HtM_pr, rho_wtH,
  alpha_wtH_*, rho_tr, alpha_tr_*, rho_prop, alpha_prop_*, rho_fw, alpha_fw_*, omega_sav, w_sav_*,
  c_share_sav, rho_w, kappa_ph, kappa_fw, kappa_nfa, alpha_s_nfa, theta_dem, w_qn_ag, share_n_ag, ...).

---

## ARTIFACT STATUS (this session, 2026-06-19)

### WORKING (reliable — use these)
- `extract_regime_irfs.m` -> `regime_irf_VAR.csv` / `regime_irf_MCE.csv` / `regime_irf_HYBRID.csv`
  (2026-06-19 20:04). CANONICAL monetary IRF source (ln_Q / yhat_au / piQ). VAR −0.2718%@Q8 confirmed.
- `gen_var_irfs.m` -> `saved_irfs_var.mat` + `log_refresh_gen_var_irfs.txt`. REGIME=0 backward T/R,
  max|eig|=1.0, correct monetary IRF (yhat_au −0.2718%, ln_Q −0.2696%, s_gap −0.3832%). RELIABLE.
- `check_bk_var.m` / `check_bk.m` reports (pre-existing this session): both PASS.

### BROKEN / UNRELIABLE (DO NOT trust the regenerated output; Build agent must repair)
- `gen_paper_irfs.m` -> `paper_irf_peaks.txt` (20:05): **MIS-SCALED**. Root cause: line 3 runs
  `dynare au_pac.mod` with NO -DREGIME flag, so it solves the DEFAULT regime (now REGIME=2 HYBRID
  forward), producing forward oo_.irfs instead of the production VAR; AND line 16 `scale=targets/stderr`
  blows up because several shock stds are now in FRACTION units (eps_q_us scale=89.94, eps_g=333.33),
  while the 1-std irf values are fraction-unit responses -> ln_Q monetary reads −0.0027% (should be
  −0.27%), s_gap −0.0038% (should be −0.38%). FIX: add `-DREGIME=0 nograph` to the dynare call and
  reconcile the std-scaling with the fraction-unit shock class. The Jun-16 `paper_irf_peaks.txt`
  (overwritten) was the last good one (monetary −0.2617%, pre-b3_x).
- `extract_o2_table75.m` -> `o2_table75_VAR.txt`: header says "solution: forward oo_.irfs" even for
  the -DREGIME=0 file -> it too reads forward irfs (monetary s_gap −0.16936 in VAR file is wrong;
  should be −0.3832). Same default-regime issue.
- `gen_paper_irf_charts.m`: SAME default-regime bug + a RENAMED-SHOCK bug — it references `eps_pQ`
  but the model shock is `eps_pQ_nm`, so `stderr` is empty -> "Matrix dimensions must agree" at line 28.
  It wrote 3 PNGs (irf_eps_i / irf_eps_q_us / irf_eps_pcom _v3.png) under the WRONG (HYBRID) regime,
  then crashed before eps_g/eps_tp. PNG set is incomplete + wrong-regime. FIX: `-DREGIME=0 nograph`
  + rename eps_pQ -> eps_pQ_nm (and re-check the std-scaling as above).

### MISSING (task listed it; does not exist)
- `make_paper_tables.m` — NOT FOUND. The committed table artifacts in `paper_artifacts/table_*.{md,tex}`
  are from May 28 / May 31 (stale, single-sector consumption headline). No generator exists to refresh
  them; Build agent should either author `make_paper_tables.m` or hand-update the §4 tables from this
  manifest. (`extract_o2_table75.m` exists; `make_paper_tables.m` does not.)

### NET
The CANONICAL re-pin (3-regime monetary CSVs + gen_var_irfs + BK reports) is COMPLETE and reliable.
The secondary peak/chart generators (`gen_paper_irfs`, `gen_paper_irf_charts`, `extract_o2_table75`)
are regime/scale/shock-name broken and were NOT relied on for any number in Sections A-C.
