# Business investment and capital-stock accelerator

> Provenance spec for the GROUND-UP working-paper rewrite. Every number is transcribed
> from `dynare/au_pac.mod` or a `data/pac_blocks/results_*.txt` with a file:line cite.
> Sources read directly 2026-06-28 against the LIVE `dynare/au_pac.mod`.

## Purpose and role in the model

This block determines **non-mining business investment** — its short-run flow law, its
desired (CES user-cost) target, the live real-WACC user cost that drives it, and the
non-mining capital stock it accumulates. It is the rate-sensitive leg of aggregate
business investment `ln_ib_level = w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_level`
(au_pac.mod:1817), with the mining leg (`ln_ib_m_level`, rate-insensitive, commodity-driven)
documented separately. The block carries:

1. The **non-mining business-investment PAC/ECM** `ln_ib_level_nm` (au_pac.mod:1905).
2. Its **desired-investment target** `ib_hat` = CES capital-demand FOC keyed off
   the EXOGENOUS effective-labour trend `ln_Leff_cyc` minus `sigma_nm*rKB_hat` (au_pac.mod:1825).
3. The **live business user cost** `rKB_hat`, driven by the real-WACC user-cost gap
   `uc_k_gap` (au_pac.mod:1831), and the **Jorgenson user cost** `uc_k`/`uc_k_gap` block
   (au_pac.mod:2557–2564) built on the blended corporate **WACC** (au_pac.mod:2618).
4. The **PEER-A Tobin's-Q capital-stock accelerator** `lambda_kacc` (au_pac.mod:1176, term at 1905).
5. The **non-mining capital stock** `ln_K_nm` (au_pac.mod:2207) and the aggregate PIM `dln_k`.

Two project-policy headlines define this block: (i) the wp1044 PAC restriction is
**REJECTED on AU data**, even on a clean ex-mining series, so the deep ECM parameters
are the wp1044 calibration imported verbatim (Option-1 fallback; Appendix G); (ii) the
target was re-anchored 2026-06-23 to the EXOGENOUS labour trend so capital does not
self-reinforce (k* = 0, TFP/labour→GDP exactly 1:1), and the accelerator was added
2026-06-25 to speed convergence the FR-BDF flow-target structurally lacks.

## Variables (name | meaning | units class)

| Variable | Meaning | Units class |
|---|---|---|
| `ln_ib_level_nm` | non-mining business-investment LEVEL (trends at g_y) | log-level (×1) |
| `ln_ib_level` | aggregate business-investment level = share-weighted composite | log-level (×1) |
| `dln_ib` | aggregate business-investment growth | log-growth (×1) |
| `ib_hat` | desired non-mining investment target (CES user-cost FOC) | de-drifted gap (×1) |
| `rKB_hat` | live business user-cost gap entering the target | fraction (×1) |
| `uc_k` | Jorgenson REAL user cost of (non-mining) capital | percent /q (×1, %) |
| `uc_k_gap` | user-cost gap = `uc_k − uc_k_ss` | percent /q (×1, %) |
| `dln_uc_k` | change in user cost | percent /q (×1, %) |
| `wacc` | blended real corporate weighted-avg cost of capital | percent /q (×1, %) |
| `ln_K_nm` | non-mining-market capital LEVEL (trends at g_y) | log-level (×1) |
| `ln_N_eff` | CES labour INPUT level (pop·partic·hours·(1−u*)), trends g_y | log-level (×1) |
| `ln_Leff_cyc` | EXOGENOUS effective-labour-SUPPLY deviation (de-drifted) | de-drifted (×1) |
| `dln_k`, `dln_k_nm` | aggregate / non-mining capital growth (PIM) | log-growth (×1) |
| `ln_lambdaN` | labour-augmenting efficiency level | log-level (×1) |
| `dln_ib_star_bar` | reporting-only "desired-investment" growth (feeds no dynamics) | log-growth (×1) |

Note the two-class units doctrine: `ib_hat`/`rKB_hat` are FRACTION-class; `uc_k`/`uc_k_gap`/
`wacc` are PERCENT-class (%/q). The `/100` in `rKB_hat = … a_rKB_uc*(uc_k_gap(-1)/100)`
(au_pac.mod:1831) is the explicit percent→fraction class seam.

## Equations (live transcription → LaTeX → plain-English)

### E1 — Aggregate business-investment composite (au_pac.mod:1817)

```
ln_ib_level =  w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_level;
```

$$\ln IB^{lev}_t = w^{ib}_{nm}\,\ln IB^{lev,nm}_t + w^{ib}_{m}\,\ln IB^{lev,m}_t$$

Aggregate business investment is the share-weighted sum of the non-mining leg (this block)
and the mining leg, with $w^{ib}_{nm}=0.79$, $w^{ib}_m=0.21$.

### E2 — Desired non-mining investment target `ib_hat` (au_pac.mod:1825)

```
ib_hat =  rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_Leff_cyc(-1) - sigma_nm*rKB_hat(-1)) + eps_var_ib;
```

$$\widehat{ib}_t = \rho_{ib}\,\widehat{ib}_{t-1} + (1-\rho_{ib})\bigl(\ell^{eff,cyc}_{t-1} - \sigma_{nm}\,\widehat{rKB}_{t-1}\bigr) + \varepsilon^{var,ib}_t$$

Flexible-accelerator (FR-BDF intensive FOC): desired non-mining capital error-corrects to
**EXOGENOUS effective labour** `ln_Leff_cyc` minus the CES-elasticity-weighted user cost.
Keying off the exogenous trend (not the capital-inclusive potential `ln_QN_nm_cyc`, used
pre-2026-06-23) pins k*=0 and breaks the capital→output→target loop, so labour/TFP→GDP
is exactly 1:1. (`eps_var_ib` is the belief-VAR aux shock; in production it is NOT shocked,
see Shocks.)

### E3 — Live business user-cost gap `rKB_hat` (au_pac.mod:1831)

```
rKB_hat =  rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100) + eps_var_rKB;
```

$$\widehat{rKB}_t = \rho_{rKB}\,\widehat{rKB}_{t-1} + a^{rKB}_{uc}\,\frac{uc^k_{gap,t-1}}{100} + \varepsilon^{var,rKB}_t$$

The live user cost is driven by the **real-WACC user-cost gap** `uc_k_gap` (which carries
i_10y + corporate spreads with the NFC accelerator + Fisher/relative-price terms), not the
policy rate alone. `/100` is the percent→fraction class seam. The belief-VAR companion
`var_rKB` stays policy-rate-only (documented seam, no h-vector regen).

### E4 — Non-mining business-investment short-run PAC/ECM (au_pac.mod:1905) — KEY

```
diff(ln_ib_level_nm) =  b0_ib*(ib_hat(-1)-ln_ib_level_nm(-1))+b1_ib*diff(ln_ib_level_nm(-1))
  +b2_ib*diff(ln_ib_level_nm(-2))+pac_expectation_pac_ib_nm+yhat_nm*b3_ib
  +lambda_kacc*((ln_N_eff(-1)+ln_lambdaN(-1))-ln_K_nm(-1))+eps_ib_nm;
```

$$\Delta\ln IB^{nm}_t = b_0(\widehat{ib}_{t-1}-\ln IB^{nm}_{t-1}) + b_1\Delta\ln IB^{nm}_{t-1} + b_2\Delta\ln IB^{nm}_{t-2}$$
$$\quad + \mathrm{PAC}^{ib,nm}_t + b_3\,\hat y^{nm}_t + \lambda_{kacc}\bigl[(\ell^{eff}_{t-1}+\lambda^N_{t-1}) - k^{nm}_{t-1}\bigr] + \varepsilon^{ib,nm}_t$$

Error-correction toward the desired-investment target `ib_hat`, plus two own-lags, the
forward PAC expectation term, a contemporaneous **non-mining output-gap accelerator**
$b_3\,\hat y^{nm}$, AND the new **capital-stock accelerator** `lambda_kacc·(desired − actual
capital)`. The capital gap is keyed off the EXOGENOUS desired capital `(ln_N_eff+ln_lambdaN)`
(=k* at SS, gap=0) so it adds NO self-reinforcement and keeps GDP 1:1 (au_pac.mod:1167–1176).
Deep params are wp1044-calibrated (PAC rejected on AU data, Appendix G).

### E5 — Growth-neutral PAC expectation (production REGIME 0/2) (au_pac.mod:1900)

```
pac_expectation_pac_ib_nm =  kappa_pac_ib*(ln_Leff_cyc(-1) - sigma_nm*rKB_hat(-1) - ib_hat(-1));
```

$$\mathrm{PAC}^{ib,nm}_t = \kappa^{pac}_{ib}\bigl(\ell^{eff,cyc}_{t-1} - \sigma_{nm}\widehat{rKB}_{t-1} - \widehat{ib}_{t-1}\bigr)$$

FR-BDF growth-neutral PAC: discounted expected target growth on the gap between the
persistent driver `X = (ln_Leff_cyc − sigma_nm·rKB_hat)` and the current target. → 0 in the
LR (ib_hat → X) so investment converges and k*=0. Backward (no forward jumper) → REGIME 0/2
compatible. The REGIME==1 (full-MCE) branch (au_pac.mod:1893) is instead the hand-rolled
m=1 forward recursion `(1-b0_ib)*beta_pac*pac(+1) + b0_ib*(ib_hat-ib_hat(-1))`.

$\kappa^{pac}_{ib} = b_0(1-\rho_{ib})/[1-(1-b_0)\beta_{pac}\rho_{ib}] = 0.0763$ (au_pac.mod:3781,
computed from b0_ib, rho_ib_aux, beta_pac).

### E6 — Jorgenson real user cost `uc_k` (au_pac.mod:2558)

```
uc_k =  (wacc - pibar_au) + 100 * delta_k - (pi_ib - piQ_dom) + alpha_CIT * tau_CIT_gap;
```

$$uc^k_t = (wacc_t - \bar\pi^{au}_t) + 100\,\delta_K - (\pi^{IB}_t - \pi^{Q,dom}_t) + \alpha_{CIT}\,\tau^{CIT}_{gap,t}$$

Real (Fisher-deflated) user cost in %/q: real WACC + depreciation (fraction→%/q via ×100) −
relative-price term (investment deflator vs **ex-mining** domestic VA price `piQ_dom`, so a
ToT windfall doesn't spike it) + the corporate-income-tax wedge. SS = `uc_k_ss` (au_pac.mod:1480).

### E7 — User-cost gap & change (au_pac.mod:2561, 2564)

```
uc_k_gap = uc_k - uc_k_ss;
dln_uc_k =  uc_k - uc_k(-1);
```
$$uc^k_{gap,t} = uc^k_t - uc^k_{ss}, \qquad \Delta uc^k_t = uc^k_t - uc^k_{t-1}$$

Stationary user-cost gap (feeds `rKB_hat`) and its change (feeds the VA-price passthrough
`gamma_uck_nm*dln_uc_k`, au_pac.mod:1886).

### E8 — Blended corporate WACC (au_pac.mod:2618)

```
wacc =  w_COE * i_COE + w_LB_firms * i_LB_firms + w_BBB * i_BBB;
```
$$wacc_t = w_{COE}\,i^{COE}_t + w_{LB}\,i^{LB}_t + w_{BBB}\,i^{BBB}_t$$

Weighted average of the cost of equity, A-rated loans, and BBB bonds; each leg is a
cash/long-rate blend plus a (leverage-driven, NFC-accelerator) credit spread
(au_pac.mod:2608–2616). $w_{COE}=0.5,\ w_{LB}=0.3,\ w_{BBB}=0.2$.

### E9 — Non-mining capital stock `ln_K_nm` (au_pac.mod:2207)

```
ln_K_nm  = ln_K_nm(-1)  + dln_k_nm + g_y;
```
$$k^{nm}_t = k^{nm}_{t-1} + \Delta k^{nm}_t + g_y$$

Non-mining-market capital level, trending at g_y (K/Y constant on the BGP). `dln_k_nm` is the
non-mining slice of aggregate capital growth (au_pac.mod:2117):
`dln_k_nm = (dln_k - w_ib_m*dln_k_m)/(1 - w_ib_m)`. The aggregate PIM is the exact
log-linear perpetual-inventory law (au_pac.mod:2031):
`dln_k = (1-delta_k-g_y/100)*dln_k(-1) + (delta_k+g_y/100)*(dln_ib-g_ib)`.

### E10 — Reporting-only desired-investment growth (au_pac.mod:2568)

```
dln_ib_star_bar =  lambda_hyst * kappa_ib_y * yhat_au - sigma_nm * (rKB_hat - rKB_hat(-1));
```
$$\Delta\ln IB^{*,bar}_t = \lambda_{hyst}\kappa_{ib,y}\hat y^{au}_t - \sigma_{nm}\Delta\widehat{rKB}_t$$

The classic FR-BDF accelerator target growth, but **reporting-only** (`ln_IB` feeds no
dynamics) and with `lambda_hyst=0` it keeps only the neutral user-cost term so `ln_IB`
reverts. This is the vestige of the wp1044 eq-63 `kappa_ib_y*yhat - sigma*ΔUC` target form;
the LIVE target is E2.

## Parameters (name | value | role | status | source)

| Param | Value | Role | Status | Source |
|---|---|---|---|---|
| `b0_ib` | 0.096 | ECM speed on (ib_hat − ib_level) | wp1044-CALIBRATED (PAC rejected on AU) | au_pac.mod:3780; `results_business_inv_nm.txt` |
| `b1_ib` | 0.33 | Δln IB lag-1 | wp1044-CALIBRATED | au_pac.mod:3783 |
| `b2_ib` | 0.11 | Δln IB lag-2 (depth-2 PAC) | wp1044-CALIBRATED | au_pac.mod:3784 |
| `b3_ib` | 0.69 | non-mining output-gap accelerator (on `yhat_nm`) | wp1044-CALIBRATED | au_pac.mod:3785 |
| `omega_ib` | 0.35 | PAC weight (wp1044) | wp1044-CALIBRATED | au_pac.mod:1163 |
| `kappa_pac_ib` | 0.0763 | growth-neutral PAC gain on (X − ib_hat) | DERIVED from b0_ib,rho_ib_aux,beta_pac | au_pac.mod:3781 |
| `lambda_kacc` | 0.05 | Tobin's-Q capital-stock accelerator speed | CALIBRATED-unidentified (cap-gap coef right-signed but insig) | au_pac.mod:1176; `estimate_capital_accelerator{,_v2}.m` |
| `sigma_nm` | 0.545 | non-mining CES substitution elasticity (loads ib_hat user cost) | ESTIMATED (CES) | au_pac.mod:1074 |
| `sigma_ces` | 0.5366 | aggregate labour-FOC CES elasticity (used in reporting `dln_ib_star_bar`, VA-price gammas) | ESTIMATED (AU labour-FOC) | au_pac.mod:1310; `results_business_inv_nm.txt:13` |
| `rho_ib_aux` | 0.694 | `ib_hat` target persistence | ESTIMATED (E-SAT aux) | au_pac.mod:3664 |
| `a_ib_y`,`a_ib_pi`,`a_ib_u` | 0.050 / 0.023 / 0.004 | belief-aux `pv_ib_aux` loadings | ESTIMATED (E-SAT aux) | au_pac.mod:3665–3667 |
| `rho_rKB_aux` | 0.162 | `rKB_hat` persistence | ESTIMATED (E-SAT aux) | au_pac.mod:3670 |
| `a_rKB_uc` | 60.0 | user-cost-gap loading on `rKB_hat` | CALIBRATED | au_pac.mod:966 |
| `a_rKB_i` | 0.242 | belief-aux policy-rate loading (`pv_rKB_aux`) | ESTIMATED (E-SAT aux) | au_pac.mod:3671 |
| `a_rKB_CIT` | 0.02 | UNUSED in realized rKB_hat (belief-aux consistency only) | retained | au_pac.mod:965 |
| `a_ib_CIT` | −0.011 | CIT loading on belief `pv_ib_aux` | ESTIMATED/aux | au_pac.mod:964 |
| `delta_k` | 0.0134 | non-mining/aggregate market capital depreciation (/q) | CALIBRATED (PIM ≈ 5.4%/yr) | au_pac.mod:1166 |
| `alpha_CIT` | 0.02 | CIT-wedge loading in `uc_k` | CALIBRATED | au_pac.mod:3716 |
| `kappa_ib_y` | 0.06 | accelerator coef in reporting `dln_ib_star_bar` (gated by lambda_hyst=0) | wp1044-CALIBRATED | au_pac.mod:1496 |
| `lambda_hyst` | 0 | LR-neutrality switch (OFF → ln_IB reverts) | CALIBRATED/OFF | au_pac.mod:1428 |
| `w_ib_nm` | 0.79 | non-mining share of business-inv FLOW | CALIBRATED (ABS 5204 T64) | au_pac.mod:1363 |
| `w_ib_m` | 0.21 | mining share of business-inv FLOW | CALIBRATED (ABS 5204 T64 FY22–23) | au_pac.mod:1359 |
| `wacc` weights `w_COE`/`w_LB_firms`/`w_BBB` | 0.5 / 0.3 / 0.2 | corporate funding-mix weights | CALIBRATED | au_pac.mod:1193–1195 |
| `omega_coe`/`omega_lb`/`omega_bbb` | 0.15 / 0.5188 / 0.10 | cash-rate share in each funding anchor | omega_lb ESTIMATED; others CALIBRATED | au_pac.mod:1477–1479 |
| `rho_wacc` | 0.9 | (declared; WACC built from spread AR(1)s) | CALIBRATED | au_pac.mod:1191 |
| `kappa_wacc` | 0.038 | WACC-related loading | CALIBRATED | au_pac.mod:1165 |
| `pi_ib` block: `rho_pib`/`alpha_pib`/`beta_pib_m`/`b_ECM_pib` | 0.4742 / −0.0861 / 0.0971 / 0.07 | BI-deflator ECM (feeds `uc_k` relative-price term) | ESTIMATED (alpha_pib insig/wrong-signed) | au_pac.mod:1253–1256 |
| `alpha_nm` | 0.35 | non-mining CES capital share (in `ln_K_nm`/CES, ≠ alpha_k=0.45) | CALIBRATED/CES | au_pac.mod:1353 |
| `uc_k_ss` | derived | user-cost SS (blended WACC + 100·delta_k − pi_ss_au) | DERIVED | au_pac.mod:1480 |

**PAC-rejection evidence** (Appendix G / §5.3): on the clean ex-mining series the AU
iterative-OLS PAC returns $b_0=1.640$ (t=4.68, explosive), $b_1=0.860$ (t=2.33), $b_2=0.580$
(t=1.71), $b_3=-0.826$ (t=−0.57, wrong-signed/insignificant), χ=0.5921, R²=0.18, N=121
(`results_business_inv_nm.txt:5–13`). The aggregate total-GFCF series is even weaker (R²≈0.09,
N=120, `results_business_inv.txt`). Verdict in the file: "non-mining REJECTS too → wp1044
Option-1 calibration is the correct fallback." The capital-accelerator estimation
(`estimate_capital_accelerator.m`) nests the lambda_kacc capital-gap term in the dln_ib ECM;
the coef is right-signed but imprecise/insignificant → lambda_kacc=0.05 calibrated small (the
`results_capital_accelerator*.txt` artefacts are empty in the repo; provenance is the script
+ commit 2b45f3f).

## Shocks (name | what it perturbs | std)

| Shock | Perturbs | std | Source |
|---|---|---|---|
| `eps_ib_nm` | non-mining business-inv short-run ECM residual (fraction) | 0.027211 | au_pac.mod:3789-block (eps_ib_nm stderr 0.027211) |
| `eps_var_ib` | belief-VAR aux target `ib_hat` | NOT SHOCKED in production | declared au_pac.mod:1581; deliberately OUT of shocks block (au_pac.mod:3917, "left OUT to avoid double-counting") |
| `eps_var_rKB` | belief-VAR aux user cost `rKB_hat` | NOT SHOCKED in production | declared au_pac.mod:1585; same exclusion |

The user-cost/WACC channel also responds to monetary, corporate-spread (`eps_COE`,
`eps_LB_firms`, `eps_BBB`), term-premium and leverage (`eps_lev`) shocks documented in the
financial block; those are not declared here.

## Reference-model counterpart

- **FR-BDF (wp736 §4.6.2) / wp1044 (§3.5.3 Eq 46)**: the source PAC business-investment
  block. Desired investment derives from the CES capital-demand FOC; the short-run PAC has
  four structural PV terms (Δq̂ at +1, Δq̄ at +1, Δlog r̂_KB at −σ, Δlog r̄_KB at −σ;
  Appendix G.1). wp1044 fits R²=0.83 on French data. **AU difference**: the restriction is
  flatly REJECTED on AU data (PV(Δq̂) free-OLS = −5.03 vs +1.00, wrong sign 5× magnitude;
  Appendix G.3) → AU uses the wp1044 deep params verbatim (Option-1 fallback), with the
  forward-looking-VA-growth FOC effectively switched off and AU dynamics entering through
  the surrounding ECM/accelerator. FR-BDF documents ~40yr BGP capital convergence as the
  consequence of its pure flow-target — AU inherits this and then partly fixes it.
- **PEER-A (Murphy/Outlook)**: the ONLY reference comparator with a faster capital
  convergence — via a **Tobin's-Q capital-stock-gap term** `a4·(q−1)`. AUSPAC ADOPTS this
  mechanism as `lambda_kacc·((ln_N_eff+ln_lambdaN) − ln_K_nm)` (2026-06-25, commit 2b45f3f),
  keyed off EXOGENOUS desired capital so it threads SS-neutrality and 1:1 GDP that the raw
  FR-BDF/ECB-BASE flow-target lacks. (ref confirmed: MEMORY reference_peera_model; the PEER-A
  PDF Tobin's-Q form noted there.)
- **ECB-BASE / ECB-MC (wp3119)**: same FR-BDF-family flow-target investment, no Tobin's-Q
  accelerator → same slow convergence AUSPAC started with. (ref TBD on exact eq numbers.)
- **PEER-B**: contributes the labour-augmenting CES architecture (`ln_N_eff + ln_lambdaN`,
  actual capital `ln_K_nm`) into which `ib_hat`/the accelerator's desired-capital is defined.
- The **rate channel** is genuinely structural in AU only via the non-mining leg: mining
  capex is rate-INSENSITIVE (`sigma_ibm=0`, t=0.92 wrong-signed), so aggregate investment is
  damped — consistent with AU DSGEs (RDP 2015-07).

## Staleness vs old paper (§4.6, Appendix G, §5.3)

Old paper sections: §4.6 (lines 1140–1253), §5.3 (1966–1972), Appendix G (3715+).
What is now WRONG or MISSING:

1. **The Tobin's-Q capital-stock accelerator `lambda_kacc=0.05` is entirely ABSENT from the
   old paper.** §4.6.1's `ln_ib_level_nm` ECM (eq at old-paper line 1171) has NO
   `lambda_kacc·((ln_N_eff+ln_lambdaN)−ln_K_nm)` term. This is the single biggest gap (LIVE
   au_pac.mod:1905; added 2026-06-25, commit 2b45f3f). Must add: the term, the PEER-A
   provenance, the calibrated-small status, and the half-life effect (~7.2→~5.2yr).

2. **The target `ib_hat` is described WRONGLY.** The old paper (Table 4.6.1; §4.6.1) says the
   target is `kappa_ib_y·yhat_nm − sigma_ces·Δln UC^K` with `rho_ib_star=0.95`, `kappa_ib_y=0.06`.
   The LIVE target (au_pac.mod:1825) is `rho_ib_aux·ib_hat(-1)+(1-rho_ib_aux)·(ln_Leff_cyc −
   sigma_nm·rKB_hat)` with **rho_ib_aux=0.694** and **sigma_nm=0.545** — re-anchored to the
   EXOGENOUS effective-labour trend (k*=0 fix, 2026-06-23, a405647) so capital does NOT chase
   its own output. The old `kappa_ib_y·yhat − sigma·ΔUC` form survives only in the
   reporting-only `dln_ib_star_bar` (au_pac.mod:2568), gated off by lambda_hyst=0. The old
   paper's `rho_ib_star=0.95` is stale; the SR accelerator output-gap now enters ONLY via
   `b3_ib·yhat_nm` in the flow law, not the target.

3. **The user cost is now driven by a REAL-WACC gap, not the old eq-27 `WACC+δ−(π^IB−π^Q)`
   read directly into the flow law.** Old paper §4.6.1 eq (line 1156) gives `UC^K = WACC + δ_K
   − (π^IB − π^Q)`. LIVE: `uc_k` (au_pac.mod:2558) adds the **CIT wedge** `+alpha_CIT·tau_CIT_gap`
   AND deflates by the **ex-mining** VA price `piQ_dom` (not aggregate `piQ`), and it reaches
   investment indirectly through `rKB_hat = … + a_rKB_uc·(uc_k_gap/100)` with `a_rKB_uc=60`
   (au_pac.mod:1831). The WACC is now an explicit blended COE/A-rated/BBB structure with an
   NFC leverage-accelerator on the spreads (au_pac.mod:2596–2618) — none of which is in §4.6.
   The old `pi_Q` (aggregate VA price) in eq-27 is stale.

Lesser staleness: §4.6 still lists `sigma_ces=0.5366` as "the" investment elasticity, but the
LIVE non-mining target uses `sigma_nm=0.545` (sigma_ces survives in reporting + VA-price
gammas). §4.6's headline IRF numbers (ln_IB −3.61% @Q15, dln_ib −0.45% @Q6, output gap
−0.329% @Q8) predate the accelerator, the Taylor-on-u-gap swap, kappa_w slope-on-PV, and the
2026-06 housing/OTC additions — all need regenerating. Appendix G and §5.3 (the PAC-rejection
evidence) remain ACCURATE and reusable; the b0/b1/b2/b3 = 0.096/0.33/0.11/0.69 calibration is
unchanged.

## Reusable framing (old-paper prose worth keeping)

- §4.6 reader's overview: the **two-leg composite** framing (non-mining wp1044 PAC fallback +
  thin rate-insensitive mining ECM) is still exactly right and well-written (old-paper 1142).
- **Appendix G in full** (the 11-variant rejection table G.1, the v3-A killer diagnostic G.3
  showing PV(Δq̂)=−5.03, the Option-2/ToT-target rejection G.4) is accurate and the canonical
  provenance for "why AU uses the French calibration." Keep verbatim.
- §5.3's economic synthesis — "neither component satisfies the strict restriction, mining
  because it is supply/commodity-driven and rate-insensitive, non-mining because the AU FOC is
  itself mis-specified" — is a clean, still-correct cross-block conclusion.
- §5.4's ERPT-into-`pi_ib` framing and §5.5's commodity-transmission diagnosis remain valid
  context for the user-cost relative-price term and the rate-insensitive mining leg.
- The "moderate, rate-sensitive-non-mining-leg + damping-mining-leg" interpretation of the
  aggregate investment IRF (§4.6.3) is the right qualitative story to carry forward — only the
  numbers need refreshing and the accelerator's faster-convergence effect added.
