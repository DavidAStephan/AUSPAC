# CO4, CO5, CO6: house-price real rate, mining VA price elasticity, growth neutrality (spec)

<!-- model-sha1: a10fb0a316cfc105667be443bd15b695ed10731d | repo-head: 8552556 | flags:  | written: 2026-11-13 -->

Status: SPEC. Nothing built, nothing estimated, no MATLAB run. The model is NTL2 (joint a10fb0a316cf, `model_facts.py --check` FRESH).
Every number below is either read from code, a compiled value (`model_facts.py`), a printed log line, or a Python read of a data file,
or it is algebra on those numbers. The algebra was done with a calculator, not a model run.
Tags: [stated] = read from code, a compiled value, a log line or a data file. [inferred] = derived from those. [assumed-absent] = searched for and not found.

## 0. The answers in brief

| row | finding | design | likely outcome (pre-registered, not measured) |
|---|---|---|---|
| CO4 | The real-rate loading is calibrated at the reference's **impact** value (−0.8253), while row 4.3 cut the correction speed sixfold (0.184 → 0.0303). The long-run effect of the rate leg therefore rose sixfold, to −6.8 % per +100 bp sustained. The housing-demand loading was rescaled to keep its long run (dwelling.m:295). The rate loading was not. | Four alternative regressors (A: expected-inflation real cash rate using the RBA G3 survey; B: real housing-lending rate; C: real 10-year rate; D: user cost in the target, estimating θ), tested in that order. Fallback E holds the reference's **long-run** ratio, α = −0.8253·λ̂/0.184 = −0.136, the treatment the housing-demand loading already gets. | E. The fit does not reject it (t +0.57, from the shipped print), while it rejects the shipped value (t +3.40). |
| CO5 | 1.366 is **not** an accounting error. In the 2021-22 IO table, commodity-priced mining output sold outside the mining division is 1.43× mining VA. Exports alone are 1.13×. Times the model's own export-price elasticity (au_pxr_wb 0.902), the accounting value is **1.288**. The value at which residual market GOS stays unchanged, 1.06, is not an accounting target: it assumes nothing is sold at home at export parity. | Restricted FY regression inside the shipped estimator (`h2b2_mining_scale`), t of the data FY slope against the slope the law produces at s* = ε*(1−ρ)/(a0p+a1p). | IMPOSE 1.288 (predicted t +1.29, acceptance band ε ∈ [1.247, 1.485]). Rejected: 1.06 (t +5.0) and 1.02/1.13 (t +5.6/+3.8). |
| CO6 | The labour block is growth-neutral on an efficiency ramp. The **consumption PAC host** is not: its weight on target growth is 0.134 against 1 − L1 = 0.99, so a permanent Δg leaves consumption 7.13·Δg below target (0.71 % for the ramp). The resulting demand gap passes through L_HAT into hours and unemployment. The wage law has no level anchor (ecm 0), so it integrates the unemployment gap, and the drift keeps growing. | One FR-BDF homogeneity term in gap form, κ_c·(AU_G_QNM − X_AU_GQREF)/100, gate au_gnt_on. It mirrors WP3's au_pq_pitar, whose κ this algebra reproduces (0.3836 vs shipped 0.38379). | Adopt if Tier D halves the ramp's U_GAP drift and moves no class-table cell. |

**A correction to the record.** §1.-1173 says the unemployment gap drifts "+0.14 pp at 50 years". The probe gives +0.139 at **Q80 (20 years)**.
At Q200 (50 years) it is **+0.213 and still rising** [stated: `evidence/night_2026-11-12/extra_arms_NTL2.txt`, eps_gtrend, AU_U_GAP row;
the live `auspac/probes/extra_arms_report.txt` is the same run, stamp 2026-11-13 03:19:56].

---

## CO4. The house-price law's real-rate loading

### CO4.1 The object as it ships

The law is generated from `auspac/blocks/dwelling.mod:556-562` and patched by DW1 (`auspac/model/apply_dwelling_expected_inflation.m:19-24`). Joint form
`auspac/model/consumption_joint.mod:2680` [stated]:

```
AU_DLN_PH = au_rho_ph*AU_DLN_PH(-1) + au_alpha_ph_y*AU_Y_GAP(-1)
          + (AU_I_GAP(-1) - (au_dwei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L) + (1-au_dwei_on)*AU_PI_GAP(-1)))/100*au_alpha_ph_r
          - au_lambda_ph*(AU_PH_GAP(-1) - AU_PH_EQ(-1)) + AU_HD_GAP(-1)*au_alpha_ph_hd + res_AU_DLN_PH;
AU_PH_GAP = AU_DLN_PH + AU_PH_GAP(-1)                                   (:2683, identity)
AU_PH_EQ  = -au_theta_uc*AU_UC_TREND(-1) - au_theta_stamp*AU_TAU_STAMP_GAP(-1)   (:2677, identity)
AU_UC_TREND = au_rho_uc_tr*AU_UC_TREND(-1) + (1-au_rho_uc_tr)*(AU_I_GAP(-1) - [same deflator])/100 + res   (:2674)
```

| leg | object | unit | value (compiled) |
|---|---|---|---|
| persistence | AU_DLN_PH(-1) | fraction/q (real house-price growth) | au_rho_ph 0.5645 ESTIMATED |
| real rate | (AU_I_GAP − expected-inflation gap)(-1)/100 | AU_I_GAP and AU_PI_GAP are **%/q** (eps_i puts +0.25 on AU_I_GAP for +100 bp p.a., `extra_arms_report.txt` eps_i Q1); the visible /100 makes it fraction/q | au_alpha_ph_r **−0.8253** CALIBRATED (`model_facts`, joint:1555) |
| correction | AU_PH_GAP(-1) − AU_PH_EQ(-1) | fraction (log real price vs linear trend, dwelling.m:240-259) | au_lambda_ph 0.0303 ESTIMATED |
| target | −θ_uc·UC_TREND(-1) − θ_s·stamp(-1) | fraction | au_theta_uc 4, au_rho_uc_tr 0.95, au_theta_stamp 2 (ported) |
| housing demand | AU_HD_GAP(-1) | fraction | au_alpha_ph_hd 0.1409 (reference 0.8547·λ̂/0.184) |
| output gap | AU_Y_GAP(-1) | fraction | au_alpha_ph_y 0 |

**Which real rate.** The nominal rate is the **cash-rate** gap, AU_I_GAP = AU_I_AU − AU_IBAR − AU_PITAR_EFF (joint:2593; AU_IBAR is a near-constant AR
(std 0.062 %/q on history) [stated, dbase]). So the regressor is already a deviation from an equilibrium nominal rate, and a separate
"deviation from equilibrium" candidate would add nothing. The deflator on the projection is **expected inflation**: the belief state AU_BS_PI_GAP
plus the no-shock wedge (R0, HY; DW1 gate au_dwei_on = 1). Full MCE uses AU_PI_GAP itself, perfect foresight (`build_joint_mce.m:296-298`, R370). The timing is
**lagged one quarter**, both rate and deflator. **On history the expected-inflation deflator equals realised inflation exactly**: max|AU_BS_PI_GAP − AU_PI_GAP| = 0
in `auspac/data/dbase_updated.mat` [stated, Python read], and X_AU_PIWEDGE = 0 there. So the block's estimator (`dwelling.m:286`,
`uc_rr = (I_GAP − PI_GAP)/100`, :196) **is** the model's regressor on history, and that regressor deflates by **realised quarterly CPI inflation, GST spike
and 2022 surge included** [inferred]. Measurement error of that size biases the loading toward zero, which may be why it is unidentified.

**The estimate as it ships.** NTL2 pilot log, `auspac/ledger/logs/NTL2_pilot.log` [stated]: OLS T 118 (1995Q1 on, without 2020Q1-2021Q4, no constant).
Persistence +0.5645 (t 6.94). Real rate **+0.0037 (t 0.02; t against −0.8253: +3.40)**, so se ≈ 0.244. Speed +0.0303 (t 1.86; against 0.184: −9.41).
Housing demand −0.0506 (t −0.35).
SHIPPED: ρ 0.5645, λ 0.0303, α_r −0.8253, α_hd 0.1409. Roots 0.922 / 0.612.

**The inconsistency in the shipped mix.** At dwelling.m:295 the housing-demand loading is rescaled to keep the reference's **long run**:
`ph4.hd = α_hd_ref·λ̂/λ_ref`. The rate loading keeps the reference's **impact** value while λ falls sixfold, so its long-run effect α_r/λ rose from −4.49 to −27.2 [inferred].

### CO4.2 Benchmark: a +100 bp real rate at the calibrated value

A sustained +100 bp p.a. real rate is +0.25 %/q, so the regressor moves by **0.0025**. With all other legs held:

| quantity | algebra | shipped (α −0.8253, λ 0.0303) | reference (λ 0.184) | fallback E (α −0.136) |
|---|---|---|---|---|
| impact, Q2 house price level (rate moves at Q1, read lagged) | α·0.0025 | **−0.206 %** | −0.206 % | −0.034 % |
| long run, direct leg | α·0.0025/λ | −6.80 % | −1.12 % | −1.12 % |
| long run, target leg (uc_trend → 0.0025) | −θ_uc·0.0025 | −1.00 % | −1.00 % | −1.00 % |
| **long run, total** | | **−7.80 %** | −2.12 % | −2.12 % |

Check on the shipped column [stated]: eps_i arm (a one-quarter +100 bp innovation, decaying, so I_GAP is +0.25 at Q1), AU_PH_GAP **−0.00206 at Q2** =
α·0.0025 exactly. The trough is −0.97 % at Q8 (`extra_arms_report.txt`).

### CO4.3 Candidate regressors (each a variable the model carries, or its history)

Sample for all: the shipped one, 1995Q1 to the frame's last quarter without 2020Q1-2021Q4, the same rows as `dwelling.m:284` (T 118). Also printed:
full (1995Q1 on) and to 2019Q4. Dependent variable everywhere: `ph_dl` = diff(AU_PH_GAP), fraction/q. Common regressors: `ph_dl(-1)`, `−(ph_gp − ph_eqh)(-1)`,
`AU_HD_GAP(-1)`, no constant (the shipped form). Constant variant also printed. The candidate replaces only the rate column `uc_rr(-1)`.

Let π^e be the RBA G3 market economists' 2-year inflation expectation, `exp2y` in `data/real_rate_q.csv` (% p.a., from 1994Q3; built by
`data/build_real_rate_q.py` from `data/abs_rba/rba_g3_data.csv`) [stated]. Its gap in model units is **x_e = exp2y/4 − AU_PIBAR** (the /4 bridge is visible; AU_PIBAR is %/q).

| id | regressor (lagged one quarter) | unit bridge | model object it stands for | theory |
|---|---|---|---|---|
| **A** | `(AU_I_GAP − x_e)/100` | %/q → fraction | the law's own projection regressor, AU_I_GAP − (AU_BS_PI_GAP + wedge): the survey stands in for the belief state on history | FR-BDF / ECB-MC deflate by **expected** inflation; removes the GST/2022 spikes from the regressor |
| **B** | `(AU_I_LH − au_lh_anchor − AU_PITAR_EFF − x_e)/100`; cross-check B0 with `AU_PI_GAP` in place of x_e | AU_I_LH is RBA F5 SVR /4, %/q (`financial.m:839-854`); au_lh_anchor 1.6674 %/q | AU_I_LH (joint:2596), the deleted AU_UC_H_GAP's rate (dwelling.mod comment at R367) | housing is financed at the mortgage rate, not the cash rate |
| **C** | C2 `(AU_I10Y_GAP − x_e)/100`; cross-check C1 `AU_RKB_GAP/100` (the indexed 10-y yield /4, demeaned, `build_dbase.m:180-184`) | %/q → fraction | AU_I10Y_GAP (joint:2554) | a long-lived asset discounts at the long real rate; the 10-y rate reacts less to the housing cycle than the cash rate |
| **D** | no direct rate leg (α_r = 0). The EC term split: regress on `−ph_gp(-1)` [coef λ], `−AU_UC_TREND(-1)` [coef λθ_uc], `−stamp(-1)` [coef λθ_s] | uc_trend fraction | AU_PH_EQ's θ_uc (ported 4) | user-cost model: the rate moves the **target** level, not growth. θ̂ = b_uc/b_λ, delta-method se. D′ also re-builds uc_trend on regressor A |

Also printed for the candidate that passes, as a sensitivity and never as the basis for adoption: 2SLS of its rate column on [own(-2), own(-3), (AU_I_US − AU_PI_US)(-1)]
(%/q, /100), with the first-stage F. The point is the endogeneity the block comment names: "the cash rate responds to the housing cycle".

### CO4.4 Instruction to the coder: `research/model_build/programmes/close_out_2026-11-13/tools/est_co4_ph.m`

Model it on `research/audits_reviews/dynamics_review_2026-11-10/evidence/night_2026-11-12/est_ph.m`. Write to `.../close_out_2026-11-13/evidence/co4_ph.txt`.

0. **Run only after the battery ends** (the pilot rewrites `dbase_updated.mat`). Copy `auspac/data/dbase_updated.mat` to the scratchpad first and read the copy.
   Print the file's mtime and `model_facts.py --stamp` in the header.
   `addpath('<dynare>/matlab'); dynare_config; db = dseries(<copy>)`. Read the reference values from `auspac/ported/model_object.json` with the `pprod` idiom of
   dwelling.m:26-27: rho_ph, alpha_ph_r, lambda_ph, alpha_ph_hd, rho_uc_tr, theta_uc, theta_stamp. **Never type them.**
1. **Rebuild the block frame exactly as dwelling.m does**, not from the dbase's later columns. Copy these line ranges verbatim: `uc_rr`/`uc_tr` (:196-203),
   the stamp gap m2_sp (:188-193), the house-price join and de-trend `ph_gp`/`ph_dl` (:219-261, data/house_price_q.csv and AU_PQ), `ph_eqh` (:264-266),
   and the sample `ph4_t` (:284).
2. **Control C0 (must pass before anything else prints):** the shipped regression must reproduce the NTL2 print to 1e-4: T 118, ρ 0.5645, α 0.0037,
   λ 0.0303, hd −0.0506, t(α vs −0.8253) +3.40. If C0 fails, stop and print the first differing coefficient (kill K1).
3. Join `data/real_rate_q.csv` on the DATE string, never by position (Check Y's class; the dwelling.m:227-239 idiom). Assert exp2y is finite on every
   regression row. Build x_e, A, B, B0, C1, C2, D as in CO4.3.
4. For each of {shipped, A, B, B0, C1, C2, D, D′} × {shipped sample, full, to 2019Q4} × {no constant, constant}, print one line in est_ph.m's format:
   T, R², DW, each coefficient with t against 0 and t against its reference (ρ 0.5114, α −0.8253, λ 0.184, θ_uc 4). Also print the law's roots
   (x² − (1+ρ−λ)x + ρ) and the **long-run house-price response to a sustained +100 bp**: 100·(α̂/λ̂ + θ_uc)·(−0.0025), with θ̂ in place of θ_uc for D.
5. **Fallback E test** on the shipped form: α_E = α_ref·λ̂/λ_ref, then t = (α̂ − α_E)/se(α̂). Predicted from the NTL2 print: α_E −0.1360, t +0.57.
6. 2SLS line for the first candidate that passes CO4.5.
7. Last line `EST CO4: DONE`.

### CO4.5 Pre-registered adoption rule

Order: A, then B, then C, then D. The first that passes is adopted, and no later one is tried for adoption.

- **Pass** (all four required): (i) right sign (α̂ < 0; for D, θ̂ > 0); (ii) |t vs 0| ≥ **1.96 for A**, the model's own concept and pre-registered first,
  and ≥ **2.50 for B, C, D** (Bonferroni over the three later tries); (iii) the same sign on the full and the to-2019Q4 samples, with |t| ≥ 1.0 on each;
  (iv) the re-estimated λ̂ in that regression stays in (0,1), the roots stay inside the unit circle, and λ̂ still rejects 0.184 at |t| ≥ 1.96.
  If λ̂ no longer rejects 0.184, the whole law is re-ruled (AUSPAC_PH=ported) rather than adopted piecemeal.
- **If A passes:** ship α̂_A (R89). The joint law is **unchanged in form**, because it already reads expected inflation on the projection.
  dwelling.m's rate column switches to regressor A for estimation only. Disclose that the survey proxies the belief state on history while the residual
  history (res_AU_DLN_PH, inverted on the realised-deflated regressor) absorbs the difference. Also disclose λ̂ and ρ̂ if they move.
- **If B or C passes:** a model change. The law's rate term reads AU_I_LH or AU_I10Y_GAP in gap form (anchor `+(AU_I_GAP(-1)-(au_dwei_on*...))/100*au_alpha_ph_r`,
  exactly once at joint:2680, with a gate). A separate short spec is needed before code, because AU_UC_TREND reads the same rate and should move with it.
- **If D passes:** θ_uc is ESTIMATED and α_r is set to 0. The rate works through the target only.
- **If none passes: E.** α_r = α_ref·λ̂/λ_ref (≈ −0.136), adopted when the shipped-form fit does not reject it (|t| < 1.96; predicted 0.57). Calibrated where
  unidentified, at the reference's long-run value, the treatment α_hd already gets. Edit in `auspac/blocks/dwelling.m:295-296` (inside the
  `~strcmp(getenv('AUSPAC_PH'),'ported')` branch):
  ```matlab
  ph4.rho = ph4_b(1); ph4.lam = ph4_b(3); ph4.hd = port_hp.au_alpha_ph_hd * ph4_b(3) / port_hp.au_lambda_ph;
  ph4.r = port_hp.au_alpha_ph_r * ph4_b(3) / port_hp.au_lambda_ph;   % ROW CO4/E: the reference's LONG-RUN rate loading, as hd
  ph4.tag = 'ESTIMATED speeds, CALIBRATED loadings (long run held)';
  set_param_value('au_rho_ph', ph4.rho); set_param_value('au_lambda_ph', ph4.lam); set_param_value('au_alpha_ph_hd', ph4.hd); set_param_value('au_alpha_ph_r', ph4.r);
  ```
  Tier D first, with `DEV_SET="au_alpha_ph_r=-0.13604"`.
- **If E is rejected too** (|t| ≥ 1.96): keep −0.8253 and keep the disclosure, now naming the sixfold long-run inflation.

### CO4.6 Tier D predictions (for E; DEV_SET, DEV_MCE=1)

- R0 eps_i: AU_PH_GAP at Q2 = −0.00206 × 0.16484 = **−0.00034** (exact: only α_r acts at Q2). Trough |AU_PH_GAP| falls from 0.97 % to roughly 0.25-0.45 %.
- Dwelling investment, monetary cell (−1.47 / −1.43 / −1.45 per +100 bp on NTL2): |·| falls, toward the record before row 4.3. Band: R0 −0.8 to −1.3.
  Consumption monetary cell: |·| falls a little (housing wealth). MCE moves the same way.
- Must not change: any sign in the class table. Arms where the real rate barely moves should change by less than 2 % of their peak.
  The R0 LR rows after the appreciation arm (dwelling investment and exports, now still moving) should settle faster, a direction only.
- Bar: the predicted Q2 value to 1e-6, no sign flip, record panel 0 edited lines.

### CO4.7 Kill clauses

K1: C0 fails, so the frame is not the block's and nothing is read. K2: a passing candidate makes the law's roots ≥ 1 or λ̂ ≤ 0, so it is not adoptable.
K3: sign instability across samples, so it is not adopted. K4 (Tier D): the Q2 check misses, or a wall fails in R0, MCE or HY at the light battery, so revert.

### CO4.8 What this reading cannot see

The survey is market economists' 2-year expectation, not households'. It is quarterly means of a survey of varying frequency. Whether the 2008+ spread
widening in the SVR (B) reflects actual paid rates (`data/au_mortgage_rate_q.csv` holds the "actual" rate; it is not a model variable) is open.
The candidates' t-statistics are not computed here: only the shipped print and the E test are pre-computed.
The house-price de-trend is linear on the full sample (dwelling.m:245), so the gap carries end-point sensitivity no candidate addresses.

---

## CO5. The mining VA price's long-run elasticity to the A$ commodity price

### CO5.1 The object as it ships

Joint `consumption_joint.mod:2890` (the dd block `prices.mod:1740-1758` plus row BW, `apply_review_rows.m:155-163`) [stated], percent-class (log×100):

```
AU_PI_Q_M = ρ·AU_PI_Q_M(-1) + α0·[Δcyc + 100ΔPCOM_L + Δ(S_GAP+S_BAR) + 100ΔXUSD_W]
          + α1·[same, lagged] − (ρ+α0+α1−1)·Δcyc
          + au_bw_on·100·(α0·ΔPBW_DEV + α1·ΔPBW_DEV(-1)) + res
AU_P_QM_L = AU_P_QM_L(-1) + AU_PI_Q_M;   AU_VN_M = AU_Q_M·exp((AU_P_QM_L + AU_PTREND_L + AU_PADJ_M)/100)   (:2896, :3457)
```

Here cyc = AU_PQ_NM_CYC, the market VA price cycle (%). 100·PCOM_L + S_GAP + S_BAR + 100·XUSD_W = 100·AU_PCOM_AUD_L, the A$ commodity price (joint:3418;
PCOM_L and XUSD_W are fraction-class, S_* percent-class, so the 100 bridges are visible). Values: ρ 0.2226 (ported), α0 1.0857, α1 −0.0236 [stated, model_facts].
In steady state (1−ρ)π = (α0+α1)·Δpa + (1−ρ)Δcyc, so **p_qm − cyc = ε·pa with ε = (α0+α1)/(1−ρ) = 1.366** [inferred].

**How α0 and α1 are estimated** (`prices.m:1131-1155`, `h2b2_mining_scale.m`) [stated]: the ported pair (α0p 1.2194, α1p −0.0265, ρ kept) is scaled by s.
s makes the law, simulated on history with zero residual, reproduce the data's **financial-year** slope of mining VA deflator inflation on the single-counted
A$ commodity regressor x0 = 100Δ(PCOM_AUD_L) + Δcyc (y = defl_mining inflation − pi_ss − PITAR_DEV, data/au_industry_deflators_q.csv, 1995 on, complete FYs).
FY sums, because the quarterly deflator is Denton-interpolated (R290). NTL2 print: **FY slope 1.2231 (se 0.0538, T 30), s 0.8904** (`NTL2_pilot.log`).
The FY slope of the simulated law is affine in s by construction (simlaw is linear in s), so from the two printed points slope(s) = 0.01365 + 1.35835·s,
and ε(s) = 1.53439·s [inferred].

### CO5.2 The accounting, and where the residual arises

The model's identity for market value added [stated, joint:3463, :3625]:

```
AU_VN_NM = AU_YEN·(1 − AU_SDN_S) − AU_VN_M − AU_VN_NMK − AU_VN_DW − AU_VN_AG − AU_TLS_N ;   AU_GOS_NM = AU_VN_NM − AU_COE_MKT
```

YEN is expenditure-side (joint:3532). Hold volumes and domestic prices fixed and raise the A$ commodity price by dp (log). Only the resource export price moves YEN.
Its long-run elasticity is au_pxr_wb = 0.902, through AU_P_XRES_STAR_L (joint:2776, AU_EN_X_RES joint:3514). So [inferred]:

```
ΔVN_NM = (wb·EN_X_RES − ε·VN_M)·dp     (the residual)
```

It is zero at **ε_M = wb·EN_X_RES/VN_M = 0.902 × 1.175 = 1.06** (the frame's last-quarter ratio; 1.18 over the last eight, 1.13 since 1995 [stated, dbase]).
At ε = 1.366 the residual falls by 0.31·VN_M·dp. That is −1.2 % of market GOS for +10 %, the "found and not fixed" item.

**But ε_M is not an accounting target.** Mining VA = (sales at the commodity price) − (inputs at domestic prices). The VA price's elasticity is
(commodity-priced gross sales)/VA. That includes **domestic** sales at export parity, and those are a cost to the buying industries, which sit in VN_NM.
ABS 5209 2021-22, Table 5 (`data/io_tables_australia.xlsx`, industry × industry; rows and columns as `data/build_io_bridge.m:66-85`) [stated, Python read]:

| IOIG | output | exports | to non-mining industries | domestic final use | VA |
|---|---|---|---|---|---|
| 0601 coal | 99,217 | 88,462 | 5,838 | 277 | 57,891 |
| 0701 oil & gas | 103,670 | 81,461 | 10,339 | 8,644 | 79,407 |
| 0801 iron ore | 139,749 | 133,431 | 5,287 | 265 | 111,656 |
| 0802 non-ferrous ores | 66,284 | 18,454 | 44,761 | 2,097 | 18,435 |
| 0901 non-metallic | 19,318 | 10,246 | 7,732 | 682 | 10,374 |
| 1001 exploration/support (service, not commodity-priced) | 28,736 | 311 | 2,585 | 6,142 | 14,949 |
| **division B** | | X_c = 332,055 (0601-0901) | D_c ≈ 85,900 (0601-0901, outside B, incl. final use) | | **VA_B 292,712** |

- S_X = X_c/VA_B = **1.134**: exports only.
- S_IO = (X_c + D_c)/VA_B = **1.428**: all commodity-priced output sold outside the division (intra-division sales net out).
- Non-mining resource exporters (IOIG 2102 non-ferrous metal manufacturing exports 55,184; 1701 3,493) gain on the export side. Their mining inputs
  (0802 → manufacturing, 42,007) cost more on the input side.

**The pre-registered theory target** is the model-consistent accounting value: every commodity-priced mining sale moves at the model's own resource-export
price elasticity:

```
ε* = au_pxr_wb · S_IO = 0.902 × 1.428 = 1.288            (objects: au_pxr_wb, compiled, estimated in prices.m:2462; S_IO, data, not yet any model object [assumed-absent])
```

At ε*, the residual's fall becomes (1.06 − 1.288)·VN_M·dp = −0.23·VN_M·dp, against −0.31 now. What remains is the domestic buyers' input cost
(legitimate), plus the gap between the frame's EN_X_RES/VN_M (1.18) and the IO's (X_c + X_nmo)/VA_B (~1.33): a definitions and vintage difference that
the coder must print and that is disclosed, not tuned.

### CO5.3 The restricted regression and its test

Inside the shipped estimator (the FY metric, the Denton-safe one). For each candidate ε: s* = ε·(1−ρ)/(α0p+α1p). The restricted law is (ρ, s*·α0p, s*·α1p).
Its FY slope is `h2b2_mining_scale(y,x0,x1,dc,fy,keep,ρ,s*·α0p,s*·α1p).ported_slope` (the function's own simulation, no code copied).
The test is **t = (FY slope_data − slope(s*))/se(FY slope_data)**, one restriction, df T−2 = 28.

Pre-computed from the affine map (the coder recomputes exactly) [inferred]:

| ε | meaning | s* | α0 / α1 | slope(s*) | t |
|---|---|---|---|---|---|
| 1.366 | shipped | 0.8904 | 1.0857 / −0.0236 | 1.2231 | 0 |
| **1.288** | **ε* = wb·S_IO (target)** | 0.8395 | 1.0236 / −0.0222 | 1.154 | **+1.29** |
| 1.428 | S_IO, no wb | 0.9306 | 1.1347 / −0.0247 | 1.278 | −1.01 |
| 1.134 / 1.023 | S_X; wb·S_X | 0.739 / 0.667 | | 1.018 / 0.920 | +3.81 / +5.64 |
| 1.06 | ε_M (residual unchanged) | 0.691 | 0.842 / −0.018 | 0.952 | +5.04 |

The data accept |t| < 1.96 for ε ∈ [1.247, 1.485].

### CO5.4 Instruction to the coder: `.../close_out_2026-11-13/tools/est_co5_pqm.m`

Output `.../evidence/co5_pqm.txt`. Run after the battery, on a copy of dbase_updated.mat, with the same header as CO4.

1. Rebuild the h2b2 inputs exactly as `prices.m:373-381` (h2a_kr, h2b_T, h2b_pi via h2a_pick) and `prices.m:1084, 1116-1143`: dpcom_f = AU_DPCOM;
   m9_ra = 100(AU_PCOM_AUD_L − AU_PCOM_L) + pqcyc; x0, x1, dc, ex, fy, keep. Use pqcyc = AU_PQ_NM_CYC from the frame. If C0 fails with it, copy prices.m's own
   pqcyc construction (~:420-440). y = h2b_pi('defl_mining') − pprod('pi_ss_au') − AU_PITAR_DEV. Read rho_pQm, alpha_pQm, alpha_pQm1 from `auspac/ported/model_object.json`.
2. **C0:** `E = h2b2_mining_scale(...)` (addpath auspac/blocks) reproduces slope 1.2231249068, se 0.0538, T 30, s 0.8904, ported slope 1.372 to 1e-6, or stop.
3. IO shares from Table 5 via `readcell` with build_io_bridge.m's indices (1-based: industry k at row k+1 and column k+1; exports col 124; final-use cols 118-123;
   output row 127; V1 row 129). Assert the row label codes 601, 701, 801, 802, 901, 1001. Print X_c, D_c (split: to manufacturing, utilities, other industries,
   final use), VA_B, S_X, S_IO, intra-division sales, and X_nmo (2102, 1701 exports). Control: S_IO 1.428 ± 0.005, S_X 1.134 ± 0.005.
4. Frame shares: EN_X_RES/VN_M on the last quarter, the last four, and the FY-sample mean. au_pxr_wb from `auspac/aux/auspac_model_object.json` (`param` list, `name`/`value`).
5. For ε ∈ {shipped, wb·S_IO, S_IO, S_X, wb·S_X, ε_M}: s*, α0, α1, slope(s*), t, LR.
6. Report only: a DOLS cross-check on FY levels (cumulated y on cumulated x0, ±1 lead and lag of Δx0, Newey-West(2)), the long-run coefficient and its t against each ε.
7. Accounting print: for +10 % permanent at fixed volumes, ΔGOS_NM/GOS_NM = (wb·EN_X_RES − ε·VN_M)·0.1/GOS_NM at launch, for each ε.
   Also the IO-legitimate part wb·(X_nmo − D_c)/VA_B·VN_M·0.1/GOS_NM.
8. `EST CO5: DONE`.

### CO5.5 Pre-registered rule

- **|t(ε*)| < 1.96 → IMPOSE ε*** (an accounting theory target the data do not reject). In the block, the restricted scale s* replaces E.s.
  **Ordering constraint:** au_pxr_wb is estimated at prices.m:~2462, after the mining law (:1144-1192), and the mining history and its residual
  (:1157-1192) depend on α0/α1. So the coder must either move the h2b2 decision and the history build after the XD estimation (after checking that XD does not read
  AU_PI_Q_M), or rebuild the mining history in a second pass. S_IO enters as a data coefficient, `s_io_mining`, appended to `data/io_division_rows.csv` by
  `data/build_io_division_rows.m`, with basis and description. It is read by the block and never typed. Tier D first: `DEV_SET="au_pqm_alpha0=1.0236,au_pqm_alpha1=-0.02225"` (the coder takes the exact values from step 5). [superseded] (a tested variant's value, not the model's)
- **|t(ε*)| ≥ 1.96 → KEEP the estimate**. Disclose line 72 reworded: the elasticity is consistent with accounting under domestic export-parity pricing when within
  [wb·S_X, S_IO]. Market GOS falling on a commodity rise is then mostly the domestic buyers' input cost, and its size is given by step 7.
- Either way, **retire the claim** "above the receipts' share, so market gross operating surplus falls" as a defect statement. The receipts share is not the target.

### CO5.6 Tier D predictions (if imposed)

- eps_pbulk (permanent +10 % wedge): AU_GOS_M Q1 +12.6 % → about +11.9 %; AU_GOS_NM Q1 −1.46 % → about −1.2 %; at Q200 −0.95 % → about −0.65 %.
  eps_pcom_tr and eps_tot_perm move the same way. **AU_YEN on these arms at Q1 is unchanged (|Δ| < 1e-4 pp)**: the VA price only re-splits value added.
- Through AU_HH_OCOR_L's trading-gain term (au_c_tg, VN_M(-1)), consumption on eps_tot_perm falls 0-8 % (R0 +0.455). GOS_M on eps_i (via ΔS_GAP) falls about 6 % in magnitude.
- Must not move: any class-table sign; any arm without a commodity price or RER move.

### CO5.7 Kill clauses and limits

K1: C0 fails. K2: the IO controls miss (layout moved). K3: t(ε*) and t(S_IO) straddle 1.96 with opposite verdicts, and the decision then rests on wb alone:
report both and adopt nothing (keep, disclose). K4 (Tier D): a wall fails.
**Cannot see:** one IO vintage (2021-22, a high-price year), so the shares move over time. How much domestic coal and gas is sold at export parity
(reservation and long-term contracts) is unknown: S_IO assumes all of it is. The model's resource exports include refined metals, which are non-mining output.
AU_INC_OUT_GAP (joint:2617) reads the commodity price at elasticity 1 × au_wqn_m, not at ε × the VN_M share (0.125 vs 0.118 per unit): a small
separate inconsistency, not part of CO5.

---

## CO6. Growth neutrality on the trend-growth ramp

### CO6.1 The arm and what drifts

`auspac/probes/extra_arms_probe.m:25, 43-45` [stated]: AU_EFF_L += 0.001·t and AU_G_QNM += 0.1 (%/q), R0, T 200. Read at Q20 / Q40 / Q80 / Q200 (NTL2):

| leg (class) | Q20 | Q40 | Q80 | Q200 |
|---|---|---|---|---|
| AU_U_GAP (pp) | +0.079 | +0.103 | +0.139 | **+0.213** |
| AU_Y_GAP (fraction) | −0.0039 | −0.0044 | −0.0035 | −0.0022 |
| AU_N % / AU_L_TOT % | −0.13 / −0.25 | −0.15 / −0.30 | −0.21 / −0.33 | −0.33 / −0.40 |
| AU_LFP_GAP / AU_H_GAP (fraction) | −0.0009 / −0.0013 | −0.0010 / −0.0014 | −0.0013 / −0.0012 | −0.0021 / −0.0007 |
| AU_W % vs efficiency (exp(Δ)−1: 2.02, 4.08, 8.33, 22.14) | 1.88 | 3.90 | 7.92 | 19.90 |
| AU_HH_COR % vs AU_YER % | 0.73 / 0.98 | 2.13 / 2.55 | 5.37 / 6.37 | 17.70 / 19.87 |
| AU_DLN_C (fraction/q; ramp 0.001) | 0.00061 | 0.00072 | 0.00083 | 0.00096 |
| AU_YH_RATIO | −0.0022 | −0.0054 | −0.0098 | −0.0147 |
| AU_KB % (capital) | 0.30 | 1.39 | 4.93 | 18.80 |

Identity check [inferred]: U_GAP = 100(1−ū)(1 − exp(N_LEVEL − 0.5·LFP_GAP)) (joint:3238, au_phi_lfp 0.5). N_LEVEL = log N − NSTAR_L (:3316); NSTAR does not move
on this arm. That gives 100·0.96·(0.00327 − 0.00106) ≈ 0.21, matching the probe. So the drift is **employment below potential**, not participation or ū.

### CO6.2 The labour block is growth-neutral on this arm [inferred from the equations]

- **Wage law** (joint:2938): dlnW = 0.14·dlnW(-1) + 0.72·(π_ss+pitar)/100 + 0.14·dlnPQ(-1) + **0.86**·dPROD_LAB − 289.9·PV_U/100 + …;
  au_ecm_pac_w = au_w_rw_gap = 0. Here L1 + prod_sr = 0.14 + 0.86 = 1 and anchor + index = 0.86 = 1 − L1, so in steady state dlnW − dPROD_LAB = π − 0.86⁻¹·κ·PV_U/100.
  Homogeneous in productivity. **But there is no level anchor**: the wage integrates PV_U. 0.21 pp of unemployment gap compounds over 150 quarters into the
  2.2 % wage shortfall in the table.
- **Price target** (joint:2731): log W − PROD_LAB − KDEEP(-1). Its growth is unchanged in steady state. The KDEEP term is a converging capital transition (KB lag −3.1 % at Q80, −1.2 % at Q200).
- **Hours host** (joint:2698): target L_O = const + LSTAR_MKT_L(-1) (:2701), labour supply only (:3577, :3589, :3223). **Its growth does not change on an
  efficiency ramp**, so its own non-homogeneity (κ_L 0.60, gap 2.0·Δg) is not triggered here. A labour-supply ramp would trigger it (see CO6.7).
- **Participation, hours per worker, the u identity**: level and gap laws, homogeneous (:3319, :3322, :3238).
- **Where demand enters:** L_TARGET = L_O + L_HAT (:2704), and L_HAT tends to AU_YHAT_NM_DEM/0.583 (:2716, l_hat_rho 0.743, n_rw 0). **A persistent market demand gap is a
  persistent hours and employment gap**, which is Okun.

### CO6.3 The non-homogeneous term: the PAC hosts' expectation of target growth

Each host is `dln X = a·(T(-1) − ln X(-1)) + Σ Lk·dln X(-k) + h_c + Σ_k tw_k·h_k·dT(-1) + gn·dT(-1) + [other legs] + gaps`.
In steady growth g of the target, with every gap at zero [inferred]:

```
a·G = (1 − ΣL − Σ tw·h_d − gn − Σ other legs' trend loading)·g − h_c ≡ κ·g − h_c
```

So h_c makes the host homogeneous at **one** growth rate, g₀ = h_c/κ, and a permanent change Δg leaves a constant gap **ΔG = κ·Δg/a**.
The g₀ implied by each constant is the sample mean growth of its target: consumption 0.68 %/q, hours 0.36, business investment 0.92, dwellings 0.74,
market price inflation 0.63 (2.5 % p.a.) [inferred]. So the PAC VAR expectations are homogeneous only at the historical mean.

**Validation:** the same algebra for the price host gives κ_pq = 1 − 0.5822 − 0.0350 + 0.00085 = 0.3836. That is WP3's shipped `au_pq_pitar` = 0.38379
(`prices.m:2304-2317`, "1 − L1 − GN − h(growth) − 100·h(PIBAR)"). The MCE twin 1 − L1 − a/(1 − β(1−a)) = −0.3069 is WP3's documented
value (`build_joint_mce.m` ROW WP3 comment) [stated]. **CO6 is the real-growth twin of WP3.**

| host (joint line) | a | ΣL | Σtw·h_d | gn | other trend legs | κ | ΔG per Δg | Δg target on the ramp? |
|---|---|---|---|---|---|---|---|---|
| **consumption** (:2338) | 0.12 | 0.01 | 0.00945 | 0.12505 | none (other legs are gaps) | **0.8555** | **7.13** | yes: OCOR ← log HH_YPOT ← YSTAR (:2341, :2344) |
| business non-mining (:2524) | 0.07 | 0.44 | 0.00237 | 0.0878 | au_binv_df 0.7762 on AU_DF_G = dln FD − **fixed** au_g_ib/100 (:2551) | −0.306 | −4.38 | yes (IB_NM_O = c + ELS(-1)) |
| dwellings (:2659) | 0.05 | 0.20 | 0.00237 | 0.1793 | none on efficiency (au_ih_pop on ΔPOP) | 0.618 | 12.4 | yes (IH_O = c + ELS(-1)) |
| mining inv. (:2425) | 0.03 | 0.240 | 0 | 0.2437 | — | 0.517 | 17.2 | yes (IB_M_O ∋ ELS) |
| hours (:2698) | 0.30 | 0.415 | −0.0141 | −0.0034 | — | 0.602 | 2.0 | **no** |
| price (:2728) | 0.05 | 0.582 | −0.0008 | 0.035 | WP3 already corrects for inflation-target changes | 0.384 | 7.7 | no (π unchanged) |

**Why consumption only.** The investment hosts' targets are investment **levels** proportional to ELS. With faster growth the stock-flow identity
needs I/K = g + δ, so a homogeneous investment target must also carry log(g+δ). Those hosts' non-homogeneity (business over-responds through the fixed-rate
AU_DF_G leg, dwellings and mining under-respond) is entangled with a **target** misspecification, and a PAC term cannot fix that. Their correction is a target
change and is disclosed, not built here. Consumption's target is potential income, with no stock-flow factor, so homogeneity is a clean theory target (impose).

**Size check [inferred]:** κ_c/a = 7.13, so the ramp (Δg 0.001) leaves consumption 0.71 % below target. That is 0.39 % of GDP of missing demand, the order of the
−0.39 to −0.44 % output gap at Q20-Q40. At Q200 the probe has consumption 2.2 pp behind output: 0.7 from the host, the rest from the falling income ratio,
which the U-gap-driven wage shortfall produces. The loop is demand gap → unemployment → wages (integrated) → income ratio → consumption target.

### CO6.4 The edit (apply_review_rows.m style; gap form; gate)

Append to `auspac/model/apply_review_rows.m` before the `if nargin >= 2` history block:

```matlab
% ---- ROW CO6 (programme CO): CONSUMPTION's PAC HOST IS HOMOGENEOUS IN TREND GROWTH. Its expectation weights target growth at
% L1 + GN + sum tw*h = 0.134 against 1 (constant h_c pins homogeneity at the sample's 0.68 %/q), so a permanent change dg in trend growth left
% consumption 7.1*dg below target (0.71 % on the +0.1 %/q ramp) and the demand gap reached unemployment through L_HAT. The FR-BDF
% term kappa*(trend growth deviation), kappa = 1 - L1 - GN - sum tw*h(target growth), the real-growth twin of WP3's au_pq_pitar. Gap form:
% X_AU_GQREF is AU_G_QNM's own path (history: its history; projection: auspac_baseline copies AU_G_QNM), so the term is zero on history,
% on the no-shock path and on every arm that does not move trend growth.
agq = 'pac_consumption_component1_pac_growth_neutrality_correction*diff(AU_HH_OCOR_L(-1))';
assert(numel(strfind(txt, agq)) == 1, 'apply_review_rows ROW CO6: the consumption host anchor');
txt = strrep(txt, agq, [agq '+au_gnt_on*au_gnt_c*(AU_G_QNM-X_AU_GQREF)/100']);
pv = @(nm) str2double(regexp(txt, ['(?m)^' nm '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once'));
hn = regexp(txt, '(?m)^(h_pac_consumption_component(\d)_var_AUX_DIFF_\d+_lag_1)\s*=', 'tokens');
assert(numel(hn) == 5, 'apply_review_rows ROW CO6: expected five component target-growth h''s, found %d', numel(hn));
tw = containers.Map({'1','2','3','4','5'}, {1, pv('au_c_tw_i'), pv('au_c_tw_pi'), pv('au_c_tw_yh'), pv('au_c_tw_tau')});
hg = 0; for k = 1:5, hg = hg + tw(hn{k}{2})*pv(hn{k}{1}); end
kc = 1 - pv('au_hh_cor_pac_L1') - pv('pac_consumption_component1_pac_growth_neutrality_correction') - hg;
assert(isfinite(kc) && kc > 0 && kc < 1, 'apply_review_rows ROW CO6: kappa %.6f not in (0,1)', kc);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_gnt_on\n\tau_gnt_c\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gnt_* not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_GQREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_GQREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf(['au_gnt_on = 1;   // ROW CO6: consumption host homogeneous in trend growth, gap form\n' ...
      'au_gnt_c = %.16g;   // ROW CO6: 1 - L1 - GN - sum tw*h(target growth), computed from this joint''s own assignments\n'], kc) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gnt_* not assigned');
```

In the history block (beside the BW/KD reference lines):

```matlab
assert(any(strcmp(db.name, 'AU_G_QNM')) && all(isfinite(db.AU_G_QNM.data)), 'apply_review_rows ROW CO6: dbase_updated lacks a finite AU_G_QNM history');
db.X_AU_GQREF = dseries(db.AU_G_QNM.data, db.dates(1), 'X_AU_GQREF');   % ROW CO6: the reference is the trend rate's own history (0.75), so the term is zero there
```

`auspac/parity/auspac_baseline.m`, after line 1118 (the BW copy, and after AU_G_QNM is set at :1001 or :1023):

```matlab
jgq = find(strcmp(exon, 'X_AU_GQREF'), 1); if ~isempty(jgq), X0(:, jgq) = X0(:, strcmp(exon, 'AU_G_QNM')); end   % ROW CO6: the reference is the trend rate's own projection
```

**Forward regimes.** HY keeps the backward host (`pac_on` false), so it keeps κ_c. In 'mce' mode the m=1 recursion has its own homogeneity:
κ_c,mce = 1 − L1 − a/(1 − β(1−a)) = **0.118** (β = beta_pac 0.98). Mirror WP3 in `build_joint_mce.m` (pac_on branch):
strrep `au_gnt_c*` → `au_gnt_c_mce*` (assert once), declare `au_gnt_c_mce`, and assign
`au_gnt_c_mce = 1 - au_hh_cor_pac_L1 - au_ecm_pac_consumption/(1 - <beta %.17g>*(1 - au_ecm_pac_consumption));`.
The host parser's `isexp` filter does not match the new term (no `pe_`, `pac_expectation_pac_` or `growth_neutrality_correction` in it) [stated:
`build_joint_mce.m:143-144`], so the term survives the rewrite, and X_AU_GQREF keeps a reader in MCE. No `pf_x_drop.m` entry is needed.

Anchor verified: the string occurs exactly once in `consumption_joint.mod` (line 2338) [stated, grep count 1]. No model name contains `gnt` or `GQREF` [stated, `model_facts --like`].

### CO6.5 Tier D predictions (DEV_PATCH of the joint + the inert baseline line; DEV_MCE=1; then `run_extra.sh` with EXTRA_ARMS=eps_gtrend on the PATCHED joint)

Null control first: with au_gnt_on = 0 the eps_gtrend arm reproduces `extra_arms_NTL2.txt` to 1e-8.

| cell (R0, eps_gtrend) | NTL2 | predicted |
|---|---|---|
| AU_DLN_C Q40 / Q80 | 0.00072 / 0.00083 | ≥ 0.00090 / 0.00097-0.00103 |
| AU_HH_COR % − AU_YER % at Q200 | −2.17 pp | within ±0.8 pp |
| AU_Y_GAP Q20-Q200 | −0.0039 … −0.0022 | within ±0.0015 |
| **AU_U_GAP Q200; drift Q80→Q200** | **+0.213; +0.074** | **|·| ≤ 0.07; |drift| ≤ 0.03** |
| AU_W % at Q200 | 19.90 | ≥ 21.0 (efficiency 22.14) |
| AU_YH_RATIO Q200 | −0.0147 | |·| halves |

**Must not move** (|Δ| < 1e-6): every R0 and MCE class-table cell (no class arm moves AU_G_QNM: arms list `class_table_report.txt:11-29` [stated]), every LR row,
the other six extra arms, and the no-shock path.

### CO6.6 Adopt / kill

- **Adopt** (land in the next light batch) if: the null control passes; U_GAP's Q200 value and its Q80→Q200 drift meet the bars; no off-ramp cell moves; the record
  panel shows zero edited lines.
- **K1:** any off-ramp cell moves more than 1e-6. That is a construction error: stop and fix, it is not a verdict.
- **K2:** the U_GAP drift at Q200 is not at least halved. The attribution is wrong: CLOSE by disclosure, carrying the measured κ table and the strip, and do not land.
- **K3:** overshoot (Y_GAP > +0.002 or U_GAP < −0.10 at any read quarter). Stop and re-examine. Do not add the investment hosts to compensate.
- **K4:** a convergence wall fails at the light battery (R0, MCE or HY). Revert.
- **K5:** the MCE build refuses an unused varexo, or au_gnt_c_mce is missing. That is a construction error.

### CO6.6a Adjudication note (2026-11-13, after Tier D, `scratchpad/extra_CO6.txt`)

- **K2 fired.** At Q200 AU_U_GAP is +0.155 (bar 0.07), and the Q80→Q200 drift is +0.069 (bar 0.03). Two other predictions also missed:
  - AU_DLN_C at Q40 is 0.00071 (predicted ≥ 0.00090).
  - AU_HH_COR − AU_YER at Q200 is −1.58 pp (predicted within ±0.8).
  - AU_YH_RATIO is unchanged (−0.0146).
- **What held:**
  - The output gap closes: −0.0017 at Q40, and −0.00002 / +0.0008 at Q120 / Q200.
  - The class panel shows 0 moves.
  - About 27 % of the unemployment-gap drift is removed.
- **Verdict: CLOSED by measurement as pre-registered. Not landed.** The bar is not moved after the result.
  - The term is an imposed homogeneity target, contradicts no estimate, and is inert off the ramp.
  - The principal may reopen it as a separate row under R435. Its claim would then be restated as the measured numbers above, not as fixing the unemployment drift.
- **What still carries the drift [inferred]:** employment falls further below potential (AU_N −0.13 % → −0.24 %, Q80→Q200) while the total output gap is about zero.
  - Mining output outgrows effective labour: log Q_M − ELS_L goes from −0.005 at Q80 to +0.034 at Q200, with mining investment at +42 %.
  - So total Y_GAP masks a negative non-mining market gap, and hours and heads follow the market gap through L_HAT.
  - The income ratio, set by the wage shortfall (−0.9 % at Q200, no level anchor), keeps the consumption target low.
  - Unprinted legs that must be read to confirm this: AU_YHAT_NM_DEM, AU_L_HAT, log AU_L_MKT − AU_L_TARGET, AU_N_M.
  - No second small labour term is supported: the hours target's growth does not move on this arm. The mining sector's growth response (x_qm_leff 0.49, mining PAC κ 0.52) is a target-design question. Disclose it.
- **If reopened and landed:** use a dedicated `X_AU_GQREF`, not `AU_G_WORLD`. A world-growth scenario would move that reference, and its equality to AU_G_QNM holds only on the no-shock path. The MCE twin coefficient (0.118) also goes in.

### CO6.7 What this reading cannot see

- Only an efficiency ramp exists. A **labour-supply / population-growth ramp** would trigger the hours host (κ_L 0.60, 2.0·Δg below target) and the dwelling host's
  explicit ΔPOP leg (au_ih_pop 1) on top of its ELS target, which reads as over-homogeneous. Neither is probed.
- The investment hosts' targets lack log(g+δ). The capital stock's response to faster growth is set by a mix of PAC lags, the fixed-rate AU_DF_G leg
  (au_g_ib 0.554 %/q) and the missing stock-flow factor. Disclosed, not built.
- The mining supply side reads ELS at x_qm_leff 0.49 by design, so mining output's share drifts on the ramp. The mining heads leaf and ROW GM's market share move with it.
- The steady-state algebra treats the VAR gap states as zero. On the ramp they are not exactly zero (YH_RATIO −0.015, PI_GAP small). That is the reason for the bars,
  not a point prediction.
- The MCE κ uses the m=1 recursion formula WP3 validated. A ramp has not been run in MCE or HY.

---

## Files

- This spec: `research/model_build/programmes/close_out_2026-11-13/specs/CO4_CO5_CO6_SPEC.md`
- To be written by the coder: `.../tools/est_co4_ph.m`, `.../tools/est_co5_pqm.m`, `.../evidence/co4_ph.txt`, `.../evidence/co5_pqm.txt`. If CO6 goes ahead:
  a DEV_PATCH script `.../tools/co6_patch.py` that applies the CO6.4 joint edit to a workspace joint, asserting the anchor once.
